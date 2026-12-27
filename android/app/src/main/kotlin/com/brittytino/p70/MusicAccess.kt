package com.brittytino.p70

import android.service.notification.NotificationListenerService

/**
 * Android needs this to exist before an app may ask which song is playing.
 * It is empty on purpose: Waddle never looks at your notifications.
 */
class MusicAccess : NotificationListenerService()
