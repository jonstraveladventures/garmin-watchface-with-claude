import Toybox.Lang;

// Today's training session, shown at the top of the face.
// Everything you edit by hand is in this one file: change it, rebuild and reinstall.
// Ask Claude to fill it in from your own plan.
module Plan {
    // One entry per weekday, Sunday first (the watch counts 1 = Sunday ... 7 = Saturday).
    // Keep each under about 20 characters so it fits the top of a round screen.
    const WEEK = [
        "Easy ride 60'",
        "Rest",
        "Run 6x3' hard",
        "Easy run 40'",
        "Strength",
        "Rest",
        "Long run 75'"
    ];

    // Particular days that override the week: [first day, last day, text], dates as yyyymmdd.
    // For example a race, a holiday or a deload week.
    const OVERRIDES = [
        [20261225, 20261226, "Rest: Christmas"],
        [20270110, 20270110, "Race: 10 km"]
    ];

    function today(ymd as Number, dayOfWeek as Number) as String {
        for (var i = 0; i < OVERRIDES.size(); i++) {
            var o = OVERRIDES[i];
            if (ymd >= (o[0] as Number) && ymd <= (o[1] as Number)) {
                return o[2] as String;
            }
        }
        return WEEK[dayOfWeek - 1];
    }

    function isRest(text as String) as Boolean {
        return text.find("Rest") == 0;
    }
}
