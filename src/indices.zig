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

fn clampRelativeHumidity(relative_humidity: f64) f64 {
    if (relative_humidity < 0.001) return 0.001;
    if (relative_humidity > 100.0) return 100.0;
    return relative_humidity;
}

/// Estimate the dew point in degrees Celsius from air temperature and relative humidity.
pub fn dewPointCelsius(temp_c: f64, relative_humidity: f64) f64 {
    const a = 17.27;
    const b = 237.7;
    const rh = clampRelativeHumidity(relative_humidity);
    const alpha = (a * temp_c) / (b + temp_c) + std.math.log(rh / 100.0);
    return (b * alpha) / (a - alpha);
}

/// Estimate the saturation vapor pressure in kilopascals.
pub fn saturationVaporPressureKpa(temp_c: f64) f64 {
    return 0.6112 * std.math.exp(17.67 * temp_c / (temp_c + 243.5));
}

/// Estimate the actual vapor pressure in kilopascals.
pub fn vaporPressureKpa(temp_c: f64, relative_humidity: f64) f64 {
    const rh = clampRelativeHumidity(relative_humidity);
    return saturationVaporPressureKpa(temp_c) * rh / 100.0;
}

/// Estimate the vapor pressure deficit in kilopascals.
pub fn vaporPressureDeficitKpa(temp_c: f64, relative_humidity: f64) f64 {
    return saturationVaporPressureKpa(temp_c) - vaporPressureKpa(temp_c, relative_humidity);
}

/// Estimate the relative humidity in percent from air temperature and dew point.
pub fn relativeHumidityFromDewPoint(temp_c: f64, dew_point_c: f64) f64 {
    const saturation_at_temp = 6.112 * std.math.exp(17.67 * temp_c / (temp_c + 243.5));
    const saturation_at_dew_point = 6.112 * std.math.exp(17.67 * dew_point_c / (dew_point_c + 243.5));
    const rh = 100.0 * saturation_at_dew_point / saturation_at_temp;
    if (rh < 0.0) return 0.0;
    if (rh > 100.0) return 100.0;
    return rh;
}

/// Estimate the absolute humidity in grams per cubic meter.
pub fn absoluteHumidityGramsPerCubicMeter(temp_c: f64, relative_humidity: f64) f64 {
    const rh = clampRelativeHumidity(relative_humidity);
    const saturation_hpa = 6.112 * std.math.exp(17.67 * temp_c / (temp_c + 243.5));
    return saturation_hpa * rh * 2.1674 / (273.15 + temp_c);
}

/// Estimate the wet-bulb temperature in degrees Celsius using the Stull formula.
pub fn wetBulbCelsius(temp_c: f64, relative_humidity: f64) f64 {
    const t = temp_c;
    const rh = clampRelativeHumidity(relative_humidity);
    const term1 = t * std.math.atan(0.151977 * std.math.sqrt(rh + 8.313659));
    const term2 = std.math.atan(t + rh);
    const term3 = std.math.atan(rh - 1.676331);
    const term4 = 0.00391838 * std.math.pow(f64, rh, 1.5) * std.math.atan(0.023101 * rh);
    return term1 + term2 - term3 + term4 - 4.686035;
}

/// Compute a temperature-humidity index in degrees Celsius.
pub fn temperatureHumidityIndex(temp_c: f64, relative_humidity: f64) f64 {
    const rh = clampRelativeHumidity(relative_humidity);
    return temp_c - (0.55 - 0.0055 * rh) * (temp_c - 14.5);
}

/// Estimate an effective temperature in degrees Celsius from temperature, humidity, and wind speed.
pub fn effectiveTemperatureCelsius(temp_c: f64, relative_humidity: f64, wind_kmh: f64) f64 {
    const rh = clampRelativeHumidity(relative_humidity);
    const wind_ms = if (wind_kmh < 0.0) 0.0 else wind_kmh / 3.6;
    const denominator = 0.68 - 0.0014 * rh + 1.0 / (1.76 + 1.4 * std.math.pow(f64, wind_ms, 0.75));
    return 37.0 - (37.0 - temp_c) / denominator - 0.29 * temp_c * (1.0 - rh / 100.0);
}

/// Convert a wind speed in kilometers per hour to a Beaufort scale number.
pub fn beaufortScale(wind_kmh: f64) u8 {
    if (wind_kmh < 0.0) return 0;
    const thresholds = [_]f64{ 1.0, 6.0, 12.0, 20.0, 29.0, 39.0, 50.0, 62.0, 75.0, 89.0, 103.0, 118.0 };
    var scale: u8 = 0;
    for (thresholds) |limit| {
        if (wind_kmh >= limit) {
            scale += 1;
        } else {
            break;
        }
    }
    return scale;
}
