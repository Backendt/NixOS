import QtQuick

QtObject {
    id: service

    readonly property int pollInterval: 15 * 60 * 1000
    readonly property int retryInterval: 60 * 1000

    property string text: ""

    // WMO weather codes, see https://open-meteo.com/en/docs
    function icon(code, isDay) {
        if (code <= 1) return isDay ? "󰖙" : "󰖔";
        if (code === 2) return "󰖕";
        if (code === 3) return "󰖐";
        if (code <= 48) return "󰖑";
        if (code <= 67) return "󰖗";
        if (code <= 77) return "󰖘";
        if (code <= 82) return "󰖖";
        if (code <= 86) return "󰖘";
        return "󰖓";
    }

    function fetchJson(url, callback) {
        let request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE) return;
            try {
                if (request.status !== 200) throw new Error("HTTP status " + request.status);
                callback(JSON.parse(request.responseText));
            } catch (error) {
                console.warn("Weather update failed:", error);
                service.text = "";
            }
        };
        request.open("GET", url);
        request.send();
    }

    function update() {
        fetchJson("https://ipwho.is/?fields=success,message,latitude,longitude", location => {
            if (!location.success) throw new Error(location.message);
            fetchJson("https://api.open-meteo.com/v1/forecast?current=temperature_2m,weather_code,is_day"
                      + "&latitude=" + location.latitude + "&longitude=" + location.longitude, weather => {
                let current = weather.current;
                service.text = icon(current.weather_code, current.is_day) + " " + Math.round(current.temperature_2m) + "°C";
            });
        });
    }

    readonly property Timer pollTimer: Timer {
        interval: service.text === "" ? service.retryInterval : service.pollInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: service.update()
    }
}
