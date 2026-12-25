const std = @import("std");

const indices = @import("indices.zig");

test "heat index increases with humidity" {
    const low = indices.heatIndexFahrenheit(90.0, 30.0);
    const high = indices.heatIndexFahrenheit(90.0, 70.0);
    try std.testing.expect(high > low);
}

test "wind chill is below air temperature" {
    const wc = indices.windChillFahrenheit(20.0, 15.0);
    try std.testing.expect(wc < 20.0);
}

test "wind chill matches known value" {
    try std.testing.expectApproxEqAbs(@as(f64, 23.7), indices.windChillFahrenheit(32.0, 10.0), 0.2);
}

test "humidex increases with dew point" {
    const low = indices.humidex(25.0, 10.0);
    const high = indices.humidex(25.0, 20.0);
    try std.testing.expect(high > low);
}

test "apparent temperature selects heat index or wind chill" {
    try std.testing.expectApproxEqAbs(indices.heatIndexCelsius(32.0, 50.0), indices.apparentTemperatureCelsius(32.0, 50.0, 5.0), 1e-12);
    try std.testing.expectApproxEqAbs(indices.windChillCelsius(-5.0, 20.0), indices.apparentTemperatureCelsius(-5.0, 50.0, 20.0), 1e-12);
}

test "dew point is below air temperature at moderate humidity" {
    const dew_point = indices.dewPointCelsius(25.0, 50.0);
    try std.testing.expect(dew_point < 25.0);
    try std.testing.expectApproxEqAbs(@as(f64, 13.84), dew_point, 0.1);
}

test "vapor pressure is reported in kilopascals" {
    try std.testing.expectApproxEqAbs(@as(f64, 1.58), indices.vaporPressureKpa(25.0, 50.0), 0.05);
}

test "saturation vapor pressure increases with temperature" {
    try std.testing.expect(indices.saturationVaporPressureKpa(30.0) > indices.saturationVaporPressureKpa(10.0));
    try std.testing.expectApproxEqAbs(@as(f64, 3.17), indices.saturationVaporPressureKpa(25.0), 0.05);
}

test "vapor pressure deficit is non-negative" {
    const vpd = indices.vaporPressureDeficitKpa(25.0, 50.0);
    try std.testing.expect(vpd >= 0.0);
    try std.testing.expectApproxEqAbs(@as(f64, 1.58), vpd, 0.05);
}

test "relative humidity round trips through dew point" {
    const rh = indices.relativeHumidityFromDewPoint(25.0, indices.dewPointCelsius(25.0, 60.0));
    try std.testing.expectApproxEqAbs(@as(f64, 60.0), rh, 0.5);
}

test "absolute humidity is positive and plausible" {
    const ah = indices.absoluteHumidityGramsPerCubicMeter(25.0, 50.0);
    try std.testing.expect(ah > 0.0);
    try std.testing.expectApproxEqAbs(@as(f64, 11.5), ah, 0.5);
}

test "wet bulb lies between dew point and air temperature" {
    const air = 25.0;
    const rh = 50.0;
    const wet_bulb = indices.wetBulbCelsius(air, rh);
    const dew_point = indices.dewPointCelsius(air, rh);
    try std.testing.expect(wet_bulb > dew_point);
    try std.testing.expect(wet_bulb < air);
    try std.testing.expectApproxEqAbs(@as(f64, 18.1), wet_bulb, 0.2);
}

test "temperature humidity index decreases with humidity" {
    const low_humidity = indices.temperatureHumidityIndex(30.0, 20.0);
    const high_humidity = indices.temperatureHumidityIndex(30.0, 80.0);
    try std.testing.expect(high_humidity < low_humidity);
}

test "effective temperature decreases with wind" {
    const calm = indices.effectiveTemperatureCelsius(20.0, 50.0, 0.0);
    const windy = indices.effectiveTemperatureCelsius(20.0, 50.0, 30.0);
    try std.testing.expect(windy < calm);
}

test "beaufort scale thresholds" {
    try std.testing.expectEqual(@as(u8, 0), indices.beaufortScale(0.5));
    try std.testing.expectEqual(@as(u8, 1), indices.beaufortScale(3.0));
    try std.testing.expectEqual(@as(u8, 6), indices.beaufortScale(45.0));
    try std.testing.expectEqual(@as(u8, 12), indices.beaufortScale(130.0));
}
