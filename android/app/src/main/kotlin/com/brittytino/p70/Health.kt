package com.brittytino.p70

import android.content.Intent
import android.net.Uri
import androidx.activity.result.ActivityResultLauncher
import androidx.fragment.app.FragmentActivity
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.contracts.ExerciseRouteRequestContract
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.ExerciseRoute
import androidx.health.connect.client.records.ExerciseRouteResult
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.Record
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.TotalCaloriesBurnedRecord
import androidx.health.connect.client.records.WeightRecord
import androidx.health.connect.client.request.AggregateGroupByPeriodRequest
import androidx.health.connect.client.request.AggregateRequest
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import java.time.Duration
import java.time.Instant
import java.time.LocalDateTime
import java.time.Period
import java.time.ZoneId
import kotlin.reflect.KClass

/** Reads what a watch wrote into Health Connect. Waddle never writes to it. */
class Health(private val activity: FragmentActivity) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val client by lazy { HealthConnectClient.getOrCreate(activity) }
    private lateinit var permissionPage: ActivityResultLauncher<Set<String>>
    private lateinit var routePage: ActivityResultLauncher<String>
    private var waiting: MethodChannel.Result? = null
    private var waitingRoute: MethodChannel.Result? = null

    private val wanted = setOf(
        ExerciseSessionRecord::class, HeartRateRecord::class, DistanceRecord::class, TotalCaloriesBurnedRecord::class,
        StepsRecord::class, SleepSessionRecord::class, WeightRecord::class,
    ).map { HealthPermission.getReadPermission(it) }.toSet()

    /** Has to happen before the activity starts. */
    fun register() {
        permissionPage = activity.registerForActivityResult(PermissionController.createRequestPermissionResultContract()) { given ->
            waiting?.success(given.count { it in wanted })
            waiting = null
        }
        routePage = activity.registerForActivityResult(ExerciseRouteRequestContract()) { route ->
            waitingRoute?.success(route?.let(::points))
            waitingRoute = null
        }
    }

    fun close() = scope.cancel()

    fun state() = when (HealthConnectClient.getSdkStatus(activity)) {
        HealthConnectClient.SDK_AVAILABLE -> "ready"
        HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED -> "install"
        else -> "none"
    }

    fun install() {
        val store = Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=com.google.android.apps.healthdata"))
        try {
            activity.startActivity(store)
        } catch (_: Exception) {
            activity.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=com.google.android.apps.healthdata")))
        }
    }

    fun ask(result: MethodChannel.Result) {
        waiting?.success(0)
        waiting = result
        permissionPage.launch(wanted)
    }

    fun granted(result: MethodChannel.Result) = run(result) {
        if (state() != "ready") 0 else client.permissionController.getGrantedPermissions().count { it in wanted }
    }

    fun read(since: Long, result: MethodChannel.Result) = run(result) {
        val from = Instant.ofEpochMilli(since)
        val now = Instant.now()
        val zone = ZoneId.systemDefault()
        val may = client.permissionController.getGrantedPermissions()
        fun may(type: KClass<out Record>) = HealthPermission.getReadPermission(type) in may

        val workouts = if (!may(ExerciseSessionRecord::class)) emptyList() else all(ExerciseSessionRecord::class, from, now).map { s ->
            val sums = setOfNotNull(
                DistanceRecord.DISTANCE_TOTAL.takeIf { may(DistanceRecord::class) },
                TotalCaloriesBurnedRecord.ENERGY_TOTAL.takeIf { may(TotalCaloriesBurnedRecord::class) },
                HeartRateRecord.BPM_AVG.takeIf { may(HeartRateRecord::class) },
                HeartRateRecord.BPM_MAX.takeIf { may(HeartRateRecord::class) },
            )
            // Only from the app that wrote the workout, so a phone and a watch are not added together.
            val a = if (sums.isEmpty()) null else client.aggregate(AggregateRequest(sums, TimeRangeFilter.between(s.startTime, s.endTime), setOf(s.metadata.dataOrigin)))
            mapOf(
                "id" to s.metadata.id, "type" to s.exerciseType, "title" to s.title.orEmpty(), "app" to s.metadata.dataOrigin.packageName,
                "start" to s.startTime.toEpochMilli(), "end" to s.endTime.toEpochMilli(),
                "metres" to a?.get(DistanceRecord.DISTANCE_TOTAL)?.inMeters, "kcal" to a?.get(TotalCaloriesBurnedRecord.ENERGY_TOTAL)?.inKilocalories,
                "heart" to a?.get(HeartRateRecord.BPM_AVG), "top" to a?.get(HeartRateRecord.BPM_MAX),
                "route" to when (s.exerciseRouteResult) { is ExerciseRouteResult.NoData -> "none"; else -> "yes" },
            )
        }

        val start = LocalDateTime.ofInstant(from, zone).toLocalDate().atStartOfDay()
        val steps = if (!may(StepsRecord::class)) emptyList() else client.aggregateGroupByPeriod(
            AggregateGroupByPeriodRequest(setOf(StepsRecord.COUNT_TOTAL), TimeRangeFilter.between(start, LocalDateTime.now()), Period.ofDays(1)),
        ).mapNotNull { d -> d.result[StepsRecord.COUNT_TOTAL]?.let { mapOf("date" to d.startTime.toLocalDate().toString(), "steps" to it) } }

        // A night belongs to the day it ends on.
        val sleep = if (!may(SleepSessionRecord::class)) emptyList() else all(SleepSessionRecord::class, from, now)
            .groupBy { it.endTime.atZone(zone).toLocalDate().toString() }
            .map { (date, nights) ->
                val longest = nights.groupBy { it.metadata.dataOrigin }.values.maxOf { app -> app.sumOf { Duration.between(it.startTime, it.endTime).toMinutes() } }
                mapOf("date" to date, "hours" to longest / 60.0)
            }

        val weight = if (!may(WeightRecord::class)) emptyList() else all(WeightRecord::class, from, now)
            .map { mapOf("date" to it.time.atZone(zone).toLocalDate().toString(), "kg" to it.weight.inKilograms) }

        mapOf("workouts" to workouts, "steps" to steps, "sleep" to sleep, "weight" to weight)
    }

    fun route(id: String, result: MethodChannel.Result) {
        scope.launch {
            try {
                when (val r = client.readRecord(ExerciseSessionRecord::class, id).record.exerciseRouteResult) {
                    is ExerciseRouteResult.Data -> result.success(points(r.exerciseRoute))
                    is ExerciseRouteResult.ConsentRequired -> {
                        waitingRoute?.success(null)
                        waitingRoute = result
                        routePage.launch(id)
                    }
                    else -> result.success(null)
                }
            } catch (e: Exception) {
                result.error("failed", e.message, null)
            }
        }
    }

    private fun points(route: ExerciseRoute) = route.route.map {
        mapOf("lat" to it.latitude, "lon" to it.longitude, "at" to it.time.toEpochMilli(), "alt" to it.altitude?.inMeters)
    }

    private suspend fun <T : Record> all(type: KClass<T>, from: Instant, to: Instant): List<T> {
        val list = mutableListOf<T>()
        var page: String? = null
        do {
            val r = client.readRecords(ReadRecordsRequest(type, TimeRangeFilter.between(from, to), pageToken = page))
            list += r.records
            page = r.pageToken
        } while (page != null)
        return list
    }

    private fun run(result: MethodChannel.Result, work: suspend () -> Any?) {
        scope.launch {
            try {
                result.success(work())
            } catch (e: Exception) {
                result.error("failed", e.message, null)
            }
        }
    }
}
