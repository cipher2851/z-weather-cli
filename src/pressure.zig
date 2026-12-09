const std = @import("std");

/// Convert hectopascals to pascals.
pub fn hectopascalsToPascals(hpa: f64) f64 {
    return hpa * 100.0;
}

/// Convert pascals to hectopascals.
pub fn pascalsToHectopascals(pa: f64) f64 {
    return pa / 100.0;
}

/// Convert hectopascals to inches of mercury.
pub fn hectopascalsToInchesOfMercury(hpa: f64) f64 {
    return hpa * 0.029529987505846;
}

/// Convert inches of mercury to hectopascals.
pub fn inchesOfMercuryToHectopascals(inhg: f64) f64 {
    return inhg / 0.029529987505846;
}

/// Convert hectopascals to millimeters of mercury.
pub fn hectopascalsToMillimetersOfMercury(hpa: f64) f64 {
    return hpa * 0.75006168279;
}

/// Convert millimeters of mercury to hectopascals.
pub fn millimetersOfMercuryToHectopascals(mmhg: f64) f64 {
    return mmhg / 0.75006168279;
}

/// Convert hectopascals to millibars. One hectopascal equals one millibar.
pub fn hectopascalsToMillibars(hpa: f64) f64 {
    return hpa;
}

/// Convert millibars to hectopascals. One millibar equals one hectopascal.
pub fn millibarsToHectopascals(mbar: f64) f64 {
    return mbar;
}

/// Estimate pressure altitude in feet from a station pressure in hectopascals.
pub fn pressureAltitudeFeet(pressure_hpa: f64) f64 {
    return 145366.45 * (1.0 - std.math.pow(f64, pressure_hpa / 1013.25, 0.190284));
}

/// Reduce a station pressure to an approximate sea-level pressure in hectopascals.
pub fn seaLevelPressure(station_hpa: f64, elevation_m: f64, temperature_c: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0) return station_hpa;
    const exponent = -5.255;
    const base = 1.0 - 0.0065 * elevation_m / temperature_k;
    if (base <= 0.0) return station_hpa;
    return station_hpa * std.math.pow(f64, base, exponent);
}

test "pressure unit conversions round trip" {
    const hpa = 1013.25;

    try std.testing.expectApproxEqAbs(hpa, pascalsToHectopascals(hectopascalsToPascals(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, inchesOfMercuryToHectopascals(hectopascalsToInchesOfMercury(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, millimetersOfMercuryToHectopascals(hectopascalsToMillimetersOfMercury(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, millibarsToHectopascals(hectopascalsToMillibars(hpa)), 1e-9);
}

test "pressure altitude is zero at standard sea level pressure" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), pressureAltitudeFeet(1013.25), 1e-9);
}

test "sea level pressure equals station pressure at sea level" {
    try std.testing.expectApproxEqAbs(@as(f64, 1000.0), seaLevelPressure(1000.0, 0.0, 15.0), 1e-9);
}
