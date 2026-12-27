/**
 * PROJECT 70 — GOOGLE APPS SCRIPT BACKEND (EXPANDED OS)
 */

function doGet(e) {
  var sheet = SpreadsheetApp.getActiveSpreadsheet().getActiveSheet();
  var data = sheet.getDataRange().getValues();
  
  if (data.length < 2) {
    return ContentService.createTextOutput(JSON.stringify({ status: 'success', checkIns: [] }))
      .setMimeType(ContentService.MimeType.JSON);
  }
  
  var checkIns = [];
  
  for (var i = 1; i < data.length; i++) {
    var row = data[i];
    if (!row[0]) continue;
    
    checkIns.push({
      date: row[0].toString(),
      weightKg: row[1],
      gymAttended: row[2] ? row[2].toString() : "yes",
      workoutType: row[3] ? row[3].toString() : "Push Day",
      cardioDone: row[4] === true || row[4] === "true" || row[4] === "TRUE",
      stepCount: row[5],
      workoutDone: row[6] === true || row[6] === "true" || row[6] === "TRUE",
      avoidedSugar: row[7] === true || row[7] === "true" || row[7] === "TRUE",
      avoidedJunk: row[8] === true || row[8] === "true" || row[8] === "TRUE",
      avoidedBiryaniFastFood: row[9] === true || row[9] === "true" || row[9] === "TRUE",
      avoidedPorno: row[10] === true || row[10] === "true" || row[10] === "TRUE",
      noInstagram: row[11] === true || row[11] === "true" || row[11] === "TRUE",
      noReelsShorts: row[12] === true || row[12] === "true" || row[12] === "TRUE",
      noDoomScrolling: row[13] === true || row[13] === "true" || row[13] === "TRUE",
      studyHours: row[14],
      ddiaMins: row[15],
      leetcodeCompleted: row[16] === true || row[16] === "true" || row[16] === "TRUE",
      productivity: row[17],
      waterLitres: row[18],
      sleepHours: row[19],
      mood: row[20],
      notes: row[21] ? row[21].toString() : ""
    });
  }
  
  return ContentService.createTextOutput(JSON.stringify({ status: 'success', checkIns: checkIns }))
    .setMimeType(ContentService.MimeType.JSON);
}

function doPost(e) {
  try {
    var sheet = SpreadsheetApp.getActiveSpreadsheet().getActiveSheet();
    
    // Create header row if empty
    if (sheet.getLastRow() === 0) {
      sheet.appendRow([
        "Date", "Weight (kg)", "Gym Attended", "Workout Type", "Cardio Done", "Step Count",
        "Workout Done", "No Sugar", "No Junk", "No Biryani/FastFood", "No Porn/Fap",
        "No Instagram", "No Reels/Shorts", "No Doom Scrolling",
        "Study (hrs)", "DDIA Reading (mins)", "LeetCode POTD",
        "Productivity (1-5)", "Water (L)", "Sleep (hrs)", "Mood (1-5)", "Notes"
      ]);
    }
    
    var body = JSON.parse(e.postData.contents);
    var checkIns = body.checkIns || [];
    var existingData = sheet.getDataRange().getValues();
    var dateRowMap = {};
    
    for (var r = 1; r < existingData.length; r++) {
      var d = existingData[r][0].toString();
      dateRowMap[d] = r + 1;
    }
    
    for (var i = 0; i < checkIns.length; i++) {
      var c = checkIns[i];
      var rowArray = [
        c.date,
        c.weightKg || "",
        c.gymAttended || "yes",
        c.workoutType || "Push Day",
        c.cardioDone ? "TRUE" : "FALSE",
        c.stepCount || 8000,
        c.workoutDone ? "TRUE" : "FALSE",
        c.avoidedSugar ? "TRUE" : "FALSE",
        c.avoidedJunk ? "TRUE" : "FALSE",
        c.avoidedBiryaniFastFood ? "TRUE" : "FALSE",
        c.avoidedPorno ? "TRUE" : "FALSE",
        c.noInstagram ? "TRUE" : "FALSE",
        c.noReelsShorts ? "TRUE" : "FALSE",
        c.noDoomScrolling ? "TRUE" : "FALSE",
        c.studyHours || 0,
        c.ddiaMins || 0,
        c.leetcodeCompleted ? "TRUE" : "FALSE",
        c.productivity || 3,
        c.waterLitres || 2.0,
        c.sleepHours || 7.0,
        c.mood || 3,
        c.notes || ""
      ];
      
      if (dateRowMap[c.date]) {
        var rowNum = dateRowMap[c.date];
        sheet.getRange(rowNum, 1, 1, rowArray.length).setValues([rowArray]);
      } else {
        sheet.appendRow(rowArray);
      }
    }
    
    return ContentService.createTextOutput(JSON.stringify({ status: 'success', count: checkIns.length }))
      .setMimeType(ContentService.MimeType.JSON);
  } catch (error) {
    return ContentService.createTextOutput(JSON.stringify({ status: 'error', message: error.toString() }))
      .setMimeType(ContentService.MimeType.JSON);
  }
}
