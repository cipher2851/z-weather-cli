const std = @import("std");

/// Convert hectopascals to pascals.
pub fn hectopascalsToPascals(hpa: f64) f64 {
    return hpa * 100.0;
}

/// Convert pascals to hectopascals.
pub fn pascalsToHectopascals(pa: f64) f64 {
    return pa / 100.0;
}

/// Convert hectopascals to kilopascals.
pub fn hectopascalsToKilopascals(hpa: f64) f64 {
    return hpa / 10.0;
}

/// Convert kilopascals to hectopascals.
pub fn kilopascalsToHectopascals(kpa: f64) f64 {
    return kpa * 10.0;
}

/// Convert hectopascals to atmospheres.
pub fn hectopascalsToAtmospheres(hpa: f64) f64 {
    return hpa / 1013.25;
}

/// Convert atmospheres to hectopascals.
pub fn atmospheresToHectopascals(atm: f64) f64 {
    return atm * 1013.25;
}

/// Convert hectopascals to bars.
pub fn hectopascalsToBars(hpa: f64) f64 {
    return hpa / 1000.0;
}

/// Convert bars to hectopascals.
pub fn barsToHectopascals(bar: f64) f64 {
    return bar * 1000.0;
}

/// Convert hectopascals to pounds per square inch.
pub fn hectopascalsToPsi(hpa: f64) f64 {
    return hpa / 68.94757293168;
}

/// Convert pounds per square inch to hectopascals.
pub fn psiToHectopascals(psi: f64) f64 {
    return psi * 68.94757293168;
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

/// Convert hectopascals to torr. Torr is treated as equivalent to millimeters of mercury.
pub fn hectopascalsToTorr(hpa: f64) f64 {
    return hectopascalsToMillimetersOfMercury(hpa);
}

/// Convert torr to hectopascals.
pub fn torrToHectopascals(torr: f64) f64 {
    return millimetersOfMercuryToHectopascals(torr);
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

/// Estimate density altitude in feet from pressure and temperature.
pub fn densityAltitudeFeet(pressure_hpa: f64, temperature_c: f64) f64 {
    const pressure_altitude = pressureAltitudeFeet(pressure_hpa);
    const standard_temperature_c = 15.0 - 0.0019812 * pressure_altitude;
    return pressure_altitude + 120.0 * (temperature_c - standard_temperature_c);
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

/// Estimate atmospheric pressure in hectopascals at a given altitude above sea level
/// using the International Standard Atmosphere (ISA) barometric formula.
pub fn pressureAtAltitude(sea_level_hpa: f64, altitude_m: f64) f64 {
    const t0: f64 = 288.15;
    const lapse: f64 = 0.0065;
    const exponent: f64 = 5.25588;
    const base = 1.0 - lapse * altitude_m / t0;
    if (base <= 0.0) return 0.0;
    return sea_level_hpa * std.math.pow(f64, base, exponent);
}

/// Estimate altitude in meters above sea level from a sea-level-referenced pressure
/// using the inverse of the ISA barometric formula.
pub fn altitudeFromPressure(sea_level_hpa: f64, pressure_hpa: f64) f64 {
    if (sea_level_hpa <= 0.0 or pressure_hpa <= 0.0) return 0.0;
    const t0: f64 = 288.15;
    const lapse: f64 = 0.0065;
    const exponent: f64 = 1.0 / 5.25588;
    const ratio = pressure_hpa / sea_level_hpa;
    const base = std.math.pow(f64, ratio, exponent);
    if (base >= 1.0) return 0.0;
    return (1.0 - base) * t0 / lapse;
}

test "pressure unit conversions round trip" {
    const hpa = 1013.25;

    try std.testing.expectApproxEqAbs(hpa, pascalsToHectopascals(hectopascalsToPascals(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, inchesOfMercuryToHectopascals(hectopascalsToInchesOfMercury(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, millimetersOfMercuryToHectopascals(hectopascalsToMillimetersOfMercury(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, millibarsToHectopascals(hectopascalsToMillibars(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, kilopascalsToHectopascals(hectopascalsToKilopascals(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, atmospheresToHectopascals(hectopascalsToAtmospheres(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, barsToHectopascals(hectopascalsToBars(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, psiToHectopascals(hectopascalsToPsi(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, torrToHectopascals(hectopascalsToTorr(hpa)), 1e-9);
}

test "pressure altitude is zero at standard sea level pressure" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), pressureAltitudeFeet(1013.25), 1e-9);
}

test "density altitude is zero at standard conditions" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), densityAltitudeFeet(1013.25, 15.0), 1e-6);
}

test "sea level pressure equals station pressure at sea level" {
    try std.testing.expectApproxEqAbs(@as(f64, 1000.0), seaLevelPressure(1000.0, 0.0, 15.0), 1e-9);
}

test "pressure at sea level altitude is unchanged" {
    try std.testing.expectApproxEqAbs(@as(f64, 1013.25), pressureAtAltitude(1013.25, 0.0), 1e-9);
}

test "pressure decreases with altitude" {
    try std.testing.expect(pressureAtAltitude(1013.25, 1000.0) < 1013.25);
}

test "pressure and altitude helpers round trip" {
    const altitude = 1500.0;
    const pressure = pressureAtAltitude(1013.25, altitude);
    try std.testing.expectApproxEqAbs(altitude, altitudeFromPressure(1013.25, pressure), 1e-6);
}
