const std = @import("std");

/// Convert a temperature from Celsius to Fahrenheit.
pub fn celsiusToFahrenheit(celsius: f64) f64 {
    return celsius * 9.0 / 5.0 + 32.0;
}

/// Convert a temperature from Fahrenheit to Celsius.
pub fn fahrenheitToCelsius(fahrenheit: f64) f64 {
    return (fahrenheit - 32.0) * 5.0 / 9.0;
}

/// Convert a temperature from Celsius to Kelvin.
pub fn celsiusToKelvin(celsius: f64) f64 {
    return celsius + 273.15;
}

/// Convert a temperature from Kelvin to Celsius.
pub fn kelvinToCelsius(kelvin: f64) f64 {
    return kelvin - 273.15;
}

/// Convert a temperature from Fahrenheit to Kelvin.
pub fn fahrenheitToKelvin(fahrenheit: f64) f64 {
    return celsiusToKelvin(fahrenheitToCelsius(fahrenheit));
}

/// Convert a temperature from Kelvin to Fahrenheit.
pub fn kelvinToFahrenheit(kelvin: f64) f64 {
    return celsiusToFahrenheit(kelvinToCelsius(kelvin));
}

/// Convert a wind speed from kilometers per hour to miles per hour.
pub fn kmhToMph(kmh: f64) f64 {
    return kmh * 0.621371192237334;
}

/// Convert a wind speed from miles per hour to kilometers per hour.
pub fn mphToKmh(mph: f64) f64 {
    return mph * 1.609344;
}

/// Convert a wind speed from kilometers per hour to meters per second.
pub fn kmhToMs(kmh: f64) f64 {
    return kmh / 3.6;
}

/// Convert a wind speed from meters per second to kilometers per hour.
pub fn msToKmh(ms: f64) f64 {
    return ms * 3.6;
}

/// Convert a wind speed from kilometers per hour to knots.
pub fn kmhToKnots(kmh: f64) f64 {
    return kmh * 0.5399568034557236;
}

/// Convert a wind speed from knots to kilometers per hour.
pub fn knotsToKmh(knots: f64) f64 {
    return knots / 0.5399568034557236;
}

/// Map a numeric WMO weather interpretation code to a human-readable condition.
pub fn weatherConditionCode(code: i64) []const u8 {
    return switch (code) {
        0 => "Clear sky",
        1 => "Mainly clear",
        2 => "Partly cloudy",
        3 => "Overcast",
        45 => "Foggy",
        48 => "Rime fog",
        51 => "Light drizzle",
        53 => "Moderate drizzle",
        55 => "Dense drizzle",
        56 => "Light freezing drizzle",
        57 => "Dense freezing drizzle",
        61 => "Slight rain",
        63 => "Moderate rain",
        65 => "Heavy rain",
        66 => "Light freezing rain",
        67 => "Heavy freezing rain",
        71 => "Slight snow",
        73 => "Moderate snow",
        75 => "Heavy snow",
        77 => "Snow grains",
        80 => "Slight rain showers",
        81 => "Moderate rain showers",
        82 => "Violent rain showers",
        85 => "Slight snow showers",
        86 => "Heavy snow showers",
        95 => "Thunderstorm",
        96 => "Thunderstorm with slight hail",
        99 => "Thunderstorm with heavy hail",
        else => "Unknown",
    };
}

/// Map a WMO weather interpretation code to a human-readable condition.
pub fn weatherCondition(code: []const u8) []const u8 {
    const parsed = std.fmt.parseInt(i64, code, 10) catch return "Unknown";
    return weatherConditionCode(parsed);
}

/// Return true when the code represents a precipitation event.
pub fn isPrecipitationCode(code: i64) bool {
    return switch (code) {
        51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 71, 73, 75, 77, 80, 81, 82, 85, 86, 95, 96, 99 => true,
        else => false,
    };
}

/// Return true when the code represents a thunderstorm.
pub fn isThunderstormCode(code: i64) bool {
    return code == 95 or code == 96 or code == 99;
}

test "celsius to fahrenheit conversion" {
    try std.testing.expectApproxEqAbs(@as(f64, 32.0), celsiusToFahrenheit(0.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 212.0), celsiusToFahrenheit(100.0), 1e-9);
}

test "fahrenheit to celsius conversion" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), fahrenheitToCelsius(32.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 100.0), fahrenheitToCelsius(212.0), 1e-9);
}

test "kelvin conversions" {
    try std.testing.expectApproxEqAbs(@as(f64, 273.15), celsiusToKelvin(0.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), kelvinToCelsius(273.15), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 373.15), fahrenheitToKelvin(212.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 212.0), kelvinToFahrenheit(373.15), 1e-9);
}

test "wind speed conversions" {
    try std.testing.expectApproxEqAbs(@as(f64, 62.1371192237334), kmhToMph(100.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 100.0), mphToKmh(62.1371192237334), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 27.77777777777778), kmhToMs(100.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 100.0), msToKmh(27.77777777777778), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 53.99568034557236), kmhToKnots(100.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 100.0), knotsToKmh(53.99568034557236), 1e-9);
}

test "weather condition mapping" {
    try std.testing.expectEqualStrings("Clear sky", weatherCondition("0"));
    try std.testing.expectEqualStrings("Heavy rain", weatherCondition("65"));
    try std.testing.expectEqualStrings("Thunderstorm", weatherCondition("95"));
    try std.testing.expectEqualStrings("Unknown", weatherCondition("not-a-code"));
}

test "weather condition code mapping" {
    try std.testing.expectEqualStrings("Clear sky", weatherConditionCode(0));
    try std.testing.expectEqualStrings("Heavy rain", weatherConditionCode(65));
    try std.testing.expectEqualStrings("Thunderstorm", weatherConditionCode(95));
    try std.testing.expectEqualStrings("Unknown", weatherConditionCode(1234));
}

test "weather code classification" {
    try std.testing.expect(isPrecipitationCode(65));
    try std.testing.expect(isPrecipitationCode(95));
    try std.testing.expect(!isPrecipitationCode(0));
    try std.testing.expect(isThunderstormCode(99));
    try std.testing.expect(!isThunderstormCode(65));
}
