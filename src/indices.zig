const std = @import("std");

fn celsiusToFahrenheit(celsius: f64) f64 {
    return celsius * 9.0 / 5.0 + 32.0;
}

fn fahrenheitToCelsius(fahrenheit: f64) f64 {
    return (fahrenheit - 32.0) * 5.0 / 9.0;
}

fn kmhToMph(kmh: f64) f64 {
    return kmh * 0.621371192237334;
}

/// Compute the heat index in degrees Fahrenheit using the Rothfusz regression.
pub fn heatIndexFahrenheit(temp_f: f64, relative_humidity: f64) f64 {
    const t = temp_f;
    const r = relative_humidity;
    return -42.379 +
        2.04901523 * t +
        10.14333127 * r -
        0.22475541 * t * r -
        0.00683783 * t * t -
        0.05481717 * r * r +
        0.00122874 * t * t * r +
        0.00085282 * t * r * r -
        0.00000199 * t * t * r * r;
}

/// Compute the heat index in degrees Celsius.
pub fn heatIndexCelsius(temp_c: f64, relative_humidity: f64) f64 {
    return fahrenheitToCelsius(heatIndexFahrenheit(celsiusToFahrenheit(temp_c), relative_humidity));
}

/// Compute the wind chill in degrees Fahrenheit using the NWS formula.
pub fn windChillFahrenheit(temp_f: f64, wind_mph: f64) f64 {
    if (temp_f > 50.0 or wind_mph < 3.0) return temp_f;
    const v = std.math.pow(f64, wind_mph, 0.16);
    return 35.74 + 0.6215 * temp_f - 35.75 * v + 0.4275 * temp_f * v;
}

/// Compute the wind chill in degrees Celsius.
pub fn windChillCelsius(temp_c: f64, wind_kmh: f64) f64 {
    return fahrenheitToCelsius(windChillFahrenheit(celsiusToFahrenheit(temp_c), kmhToMph(wind_kmh)));
}

/// Compute the humidex from air temperature and dew point, both in Celsius.
pub fn humidex(temp_c: f64, dew_point_c: f64) f64 {
    const e = 6.11 * std.math.exp(5417.7530 * (1.0 / 273.16 - 1.0 / (dew_point_c + 273.16)));
    return temp_c + 0.5555 * (e - 10.0);
}

/// Choose an apparent temperature based on the current conditions.
pub fn apparentTemperatureCelsius(temp_c: f64, relative_humidity: f64, wind_kmh: f64) f64 {
    const temp_f = celsiusToFahrenheit(temp_c);
    if (temp_f >= 80.0) return heatIndexCelsius(temp_c, relative_humidity);
    if (temp_f <= 50.0) return windChillCelsius(temp_c, wind_kmh);
    return temp_c;
}
