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
