const std = @import("std");

/// Convert a temperature from Celsius to Fahrenheit.
pub fn celsiusToFahrenheit(celsius: f64) f64 {
    return celsius * 9.0 / 5.0 + 32.0;
}

/// Convert a temperature from Fahrenheit to Celsius.
pub fn fahrenheitToCelsius(fahrenheit: f64) f64 {
    return (fahrenheit - 32.0) * 5.0 / 9.0;
}

/// Map a WMO weather interpretation code to a human-readable condition.
pub fn weatherCondition(code: []const u8) []const u8 {
    if (std.mem.eql(u8, code, "0")) return "Clear sky";
    if (std.mem.eql(u8, code, "1")) return "Mainly clear";
    if (std.mem.eql(u8, code, "2")) return "Partly cloudy";
    if (std.mem.eql(u8, code, "3")) return "Overcast";
    if (std.mem.eql(u8, code, "45")) return "Foggy";
    if (std.mem.eql(u8, code, "48")) return "Rime fog";
    if (std.mem.eql(u8, code, "51")) return "Light drizzle";
    if (std.mem.eql(u8, code, "53")) return "Moderate drizzle";
    if (std.mem.eql(u8, code, "55")) return "Dense drizzle";
    if (std.mem.eql(u8, code, "56")) return "Light freezing drizzle";
    if (std.mem.eql(u8, code, "57")) return "Dense freezing drizzle";
    if (std.mem.eql(u8, code, "61")) return "Slight rain";
    if (std.mem.eql(u8, code, "63")) return "Moderate rain";
    if (std.mem.eql(u8, code, "65")) return "Heavy rain";
    if (std.mem.eql(u8, code, "66")) return "Light freezing rain";
    if (std.mem.eql(u8, code, "67")) return "Heavy freezing rain";
    if (std.mem.eql(u8, code, "71")) return "Slight snow";
    if (std.mem.eql(u8, code, "73")) return "Moderate snow";
    if (std.mem.eql(u8, code, "75")) return "Heavy snow";
    if (std.mem.eql(u8, code, "77")) return "Snow grains";
    if (std.mem.eql(u8, code, "80")) return "Slight rain showers";
    if (std.mem.eql(u8, code, "81")) return "Moderate rain showers";
    if (std.mem.eql(u8, code, "82")) return "Violent rain showers";
    if (std.mem.eql(u8, code, "85")) return "Slight snow showers";
    if (std.mem.eql(u8, code, "86")) return "Heavy snow showers";
    if (std.mem.eql(u8, code, "95")) return "Thunderstorm";
    if (std.mem.eql(u8, code, "96")) return "Thunderstorm with slight hail";
    if (std.mem.eql(u8, code, "99")) return "Thunderstorm with heavy hail";
    return "Unknown";
}

test "celsius to fahrenheit conversion" {
    try std.testing.expectApproxEqAbs(@as(f64, 32.0), celsiusToFahrenheit(0.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 212.0), celsiusToFahrenheit(100.0), 1e-9);
}

test "fahrenheit to celsius conversion" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), fahrenheitToCelsius(32.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 100.0), fahrenheitToCelsius(212.0), 1e-9);
}

test "weather condition mapping" {
    try std.testing.expectEqualStrings("Clear sky", weatherCondition("0"));
    try std.testing.expectEqualStrings("Heavy rain", weatherCondition("65"));
    try std.testing.expectEqualStrings("Thunderstorm", weatherCondition("95"));
    try std.testing.expectEqualStrings("Unknown", weatherCondition("not-a-code"));
}
