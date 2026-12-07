const std = @import("std");

const weather = @import("weather.zig");

test "temperature conversions round trip" {
    try std.testing.expectApproxEqAbs(@as(f64, 32.0), weather.celsiusToFahrenheit(0.0), 1e-12);
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), weather.fahrenheitToCelsius(32.0), 1e-12);
    try std.testing.expectApproxEqAbs(@as(f64, 273.15), weather.celsiusToKelvin(0.0), 1e-12);
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), weather.kelvinToCelsius(273.15), 1e-12);
    try std.testing.expectApproxEqAbs(@as(f64, 32.0), weather.kelvinToFahrenheit(273.15), 1e-12);
    try std.testing.expectApproxEqAbs(@as(f64, 273.15), weather.fahrenheitToKelvin(32.0), 1e-12);
}

test "wind speed conversions round trip" {
    const kmh = 100.0;

    try std.testing.expectApproxEqAbs(kmh, weather.mphToKmh(weather.kmhToMph(kmh)), 1e-9);
    try std.testing.expectApproxEqAbs(kmh, weather.msToKmh(weather.kmhToMs(kmh)), 1e-9);
    try std.testing.expectApproxEqAbs(kmh, weather.knotsToKmh(weather.kmhToKnots(kmh)), 1e-9);
}
