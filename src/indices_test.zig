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

test "temperature humidity index increases with humidity" {
    const low_humidity = indices.temperatureHumidityIndex(30.0, 20.0);
    const high_humidity = indices.temperatureHumidityIndex(30.0, 80.0);
    try std.testing.expect(high_humidity > low_humidity);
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

test "mixing ratio is positive and increases with humidity" {
    const dry = indices.mixingRatioKgPerKg(25.0, 30.0, 1013.25);
    const moist = indices.mixingRatioKgPerKg(25.0, 80.0, 1013.25);
    try std.testing.expect(moist > dry);
    try std.testing.expect(dry > 0.0);
}

test "specific humidity is less than mixing ratio" {
    const mixing_ratio = indices.mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const specific_humidity = indices.specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    try std.testing.expect(specific_humidity > 0.0);
    try std.testing.expect(specific_humidity < mixing_ratio);
}

test "virtual temperature exceeds air temperature for moist air" {
    const virtual_temperature = indices.virtualTemperatureCelsius(25.0, 50.0, 1013.25);
    try std.testing.expect(virtual_temperature > 25.0);
}

test "potential temperature is unchanged at 1000 hPa" {
    try std.testing.expectApproxEqAbs(@as(f64, 25.0), indices.potentialTemperatureCelsius(25.0, 1000.0), 1e-9);
}

test "potential temperature increases as pressure decreases" {
    try std.testing.expect(indices.potentialTemperatureCelsius(25.0, 500.0) > indices.potentialTemperatureCelsius(25.0, 1000.0));
}

test "cloud base height follows temperature dew point spread" {
    try std.testing.expectApproxEqAbs(@as(f64, 1250.0), indices.cloudBaseHeightMeters(25.0, 15.0), 1e-12);
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), indices.cloudBaseHeightMeters(15.0, 20.0), 1e-12);
}

test "lcl temperature is below surface temperature" {
    const lcl_temperature = indices.lclTemperatureCelsius(25.0, 50.0);
    try std.testing.expect(lcl_temperature < 25.0);
    try std.testing.expectApproxEqAbs(@as(f64, 11.3), lcl_temperature, 1.0);
}

test "frost point is below air temperature" {
    const frost_point = indices.frostPointCelsius(-10.0, 80.0);
    try std.testing.expect(frost_point < -10.0);
}

test "lapse rate is positive for decreasing temperature with height" {
    try std.testing.expectApproxEqAbs(@as(f64, 6.5), indices.lapseRateCelsiusPerKm(25.0, 18.5, 1000.0), 1e-12);
}

test "relative humidity round trips through vapor pressure" {
    const relative_humidity = indices.relativeHumidityFromVaporPressure(25.0, indices.vaporPressureKpa(25.0, 60.0));
    try std.testing.expectApproxEqAbs(@as(f64, 60.0), relative_humidity, 1e-9);
}

test "virtual potential temperature exceeds potential temperature" {
    const potential_temperature = indices.potentialTemperatureCelsius(25.0, 1013.25);
    const virtual_potential_temperature = indices.virtualPotentialTemperatureCelsius(25.0, 50.0, 1013.25);
    try std.testing.expect(virtual_potential_temperature > potential_temperature);
}

test "dew point spread is non-negative for unsaturated air" {
    try std.testing.expect(indices.dewPointSpreadCelsius(25.0, 15.0) > 0.0);
}

test "mixing ratio round trips through vapor pressure" {
    const vapor_pressure_hpa = indices.vaporPressureKpa(25.0, 60.0) * 10.0;
    const mixing_ratio = indices.mixingRatioFromVaporPressure(vapor_pressure_hpa, 1013.25);
    try std.testing.expectApproxEqAbs(indices.vaporPressureFromMixingRatio(mixing_ratio, 1013.25), vapor_pressure_hpa, 1e-9);
}

test "specific humidity from vapor pressure is positive" {
    const specific_humidity = indices.specificHumidityFromVaporPressure(indices.vaporPressureKpa(25.0, 50.0) * 10.0, 1013.25);
    try std.testing.expect(specific_humidity > 0.0);
    try std.testing.expect(specific_humidity < 1.0);
}

test "relative humidity round trips through mixing ratio" {
    const mixing_ratio = indices.mixingRatioKgPerKg(25.0, 60.0, 1013.25);
    const relative_humidity = indices.relativeHumidityFromMixingRatio(mixing_ratio, 25.0, 1013.25);
    try std.testing.expectApproxEqAbs(@as(f64, 60.0), relative_humidity, 0.5);
}

test "dew point round trips through vapor pressure" {
    const vapor_pressure_kpa = indices.vaporPressureKpa(20.0, 55.0);
    const dew_point = indices.dewPointFromVaporPressure(vapor_pressure_kpa);
    try std.testing.expectApproxEqAbs(indices.vaporPressureKpa(dew_point, 100.0), vapor_pressure_kpa, 0.05);
}

test "mixing ratio round trips through specific humidity" {
    const mixing_ratio = indices.mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const specific_humidity = indices.specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(mixing_ratio, indices.mixingRatioFromSpecificHumidity(specific_humidity), 1e-12);
}

test "virtual temperature from mixing ratio exceeds air temperature" {
    const mixing_ratio = indices.mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const virtual_temperature = indices.virtualTemperatureFromMixingRatio(25.0, mixing_ratio);
    try std.testing.expect(virtual_temperature > 25.0);
}

test "k index increases with low level moisture" {
    const dry = indices.kIndexCelsius(20.0, 10.0, -10.0, 5.0, 0.0);
    const moist = indices.kIndexCelsius(20.0, 10.0, -10.0, 15.0, 5.0);
    try std.testing.expect(moist > dry);
}

test "total totals index increases with low level moisture" {
    const dry = indices.totalTotalsIndexCelsius(20.0, -10.0, 5.0);
    const moist = indices.totalTotalsIndexCelsius(20.0, -10.0, 15.0);
    try std.testing.expect(moist > dry);
}

test "lifted index is negative for unstable air" {
    try std.testing.expect(indices.liftedIndexCelsius(5.0, 8.0) < 0.0);
}

test "equivalent potential temperature exceeds potential temperature" {
    const potential_temperature = indices.potentialTemperatureCelsius(25.0, 1013.25);
    const equivalent_potential_temperature = indices.equivalentPotentialTemperatureCelsius(25.0, 50.0, 1013.25);
    try std.testing.expect(equivalent_potential_temperature > potential_temperature);
}

test "vapor pressure from dew point matches saturation" {
    const dew_point: f64 = 15.0;
    try std.testing.expectApproxEqAbs(indices.saturationVaporPressureKpa(dew_point), indices.vaporPressureFromDewPointKpa(dew_point), 1e-12);
}

test "absolute humidity round trips through dew point" {
    const dew_point = indices.dewPointCelsius(25.0, 50.0);
    const from_dew_point = indices.absoluteHumidityFromDewPointGramsPerCubicMeter(25.0, dew_point);
    const expected = indices.absoluteHumidityGramsPerCubicMeter(25.0, 50.0);
    try std.testing.expectApproxEqAbs(expected, from_dew_point, 1e-9);
}

test "mixing ratio round trips through dew point" {
    const dew_point = indices.dewPointCelsius(25.0, 60.0);
    const from_dew_point = indices.mixingRatioFromDewPointKgPerKg(dew_point, 1013.25);
    const expected = indices.mixingRatioKgPerKg(25.0, 60.0, 1013.25);
    try std.testing.expectApproxEqAbs(expected, from_dew_point, 1e-9);
}

test "specific humidity round trips through dew point" {
    const dew_point = indices.dewPointCelsius(25.0, 60.0);
    const from_dew_point = indices.specificHumidityFromDewPointKgPerKg(dew_point, 1013.25);
    const expected = indices.specificHumidityKgPerKg(25.0, 60.0, 1013.25);
    try std.testing.expectApproxEqAbs(expected, from_dew_point, 1e-9);
}

test "dew point round trips through mixing ratio" {
    const vapor_pressure_kpa = indices.vaporPressureKpa(25.0, 50.0);
    const mixing_ratio = indices.mixingRatioFromVaporPressure(vapor_pressure_kpa * 10.0, 1013.25);
    const dew_point = indices.dewPointFromMixingRatioCelsius(mixing_ratio, 1013.25);
    try std.testing.expectApproxEqAbs(vapor_pressure_kpa, indices.vaporPressureFromDewPointKpa(dew_point), 0.01);
}

test "relative humidity round trips through absolute humidity" {
    const absolute_humidity = indices.absoluteHumidityGramsPerCubicMeter(25.0, 50.0);
    const relative_humidity = indices.relativeHumidityFromAbsoluteHumidity(25.0, absolute_humidity);
    try std.testing.expectApproxEqAbs(@as(f64, 50.0), relative_humidity, 1e-9);
}

test "mixing ratio round trips through absolute humidity" {
    const absolute_humidity = indices.absoluteHumidityGramsPerCubicMeter(25.0, 50.0);
    const mixing_ratio = indices.mixingRatioFromAbsoluteHumidityKgPerKg(absolute_humidity, 25.0, 1013.25);
    const expected = indices.mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(expected, mixing_ratio, 1e-9);
}

test "specific humidity round trips through absolute humidity" {
    const absolute_humidity = indices.absoluteHumidityGramsPerCubicMeter(25.0, 50.0);
    const specific_humidity = indices.specificHumidityFromAbsoluteHumidityKgPerKg(absolute_humidity, 25.0, 1013.25);
    const expected = indices.specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(expected, specific_humidity, 1e-9);
}

test "australian apparent temperature responds to wind and humidity" {
    const calm = indices.australianApparentTemperatureCelsius(25.0, 50.0, 0.0);
    const windy = indices.australianApparentTemperatureCelsius(25.0, 50.0, 30.0);
    const moist = indices.australianApparentTemperatureCelsius(25.0, 80.0, 0.0);
    try std.testing.expect(windy < calm);
    try std.testing.expect(moist > calm);
}

test "apparent temperature Fahrenheit selects heat index or wind chill" {
    try std.testing.expectApproxEqAbs(indices.heatIndexFahrenheit(95.0, 50.0), indices.apparentTemperatureFahrenheit(95.0, 50.0, 5.0), 1e-12);
    try std.testing.expectApproxEqAbs(indices.windChillFahrenheit(20.0, 15.0), indices.apparentTemperatureFahrenheit(20.0, 50.0, 15.0), 1e-12);
    try std.testing.expectApproxEqAbs(@as(f64, 60.0), indices.apparentTemperatureFahrenheit(60.0, 50.0, 5.0), 1e-12);
}

test "vertical and cross totals compose total totals" {
    try std.testing.expectApproxEqAbs(indices.totalTotalsIndexCelsius(20.0, -10.0, 5.0), indices.verticalTotalsCelsius(20.0, -10.0) + indices.crossTotalsCelsius(5.0, -10.0), 1e-12);
}

test "potential temperature round trips through temperature" {
    const potential = indices.potentialTemperatureCelsius(25.0, 850.0);
    try std.testing.expectApproxEqAbs(@as(f64, 25.0), indices.temperatureFromPotentialTemperatureCelsius(potential, 850.0), 1e-9);
}

test "pressure round trips through potential temperature" {
    const potential = indices.potentialTemperatureCelsius(25.0, 850.0);
    try std.testing.expectApproxEqAbs(@as(f64, 850.0), indices.pressureFromPotentialTemperatureCelsius(25.0, potential), 1e-9);
}

test "virtual temperature conversions round trip" {
    const mixing_ratio = indices.mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const specific_humidity = indices.specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    const virtual_temperature = indices.virtualTemperatureFromSpecificHumidityCelsius(25.0, specific_humidity);
    try std.testing.expectApproxEqAbs(indices.virtualTemperatureCelsius(25.0, 50.0, 1013.25), virtual_temperature, 1e-12);
    const recovered = indices.mixingRatioFromVirtualTemperatureCelsius(virtual_temperature, 25.0);
    try std.testing.expectApproxEqAbs(mixing_ratio, recovered, 1e-12);
}

test "temperature recovers from virtual temperature" {
    const mixing_ratio = indices.mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const virtual_temperature = indices.virtualTemperatureFromMixingRatio(25.0, mixing_ratio);
    try std.testing.expectApproxEqAbs(@as(f64, 25.0), indices.temperatureFromVirtualTemperatureCelsius(virtual_temperature, mixing_ratio), 1e-9);
}

test "relative humidity recovers from virtual temperature" {
    const virtual_temperature = indices.virtualTemperatureCelsius(25.0, 50.0, 1013.25);
    const relative_humidity = indices.relativeHumidityFromVirtualTemperatureCelsius(25.0, virtual_temperature, 1013.25);
    try std.testing.expectApproxEqAbs(@as(f64, 50.0), relative_humidity, 0.5);
}

test "dew point recovers from virtual temperature" {
    const virtual_temperature = indices.virtualTemperatureCelsius(25.0, 60.0, 1013.25);
    const dew_point = indices.dewPointFromVirtualTemperatureCelsius(virtual_temperature, 25.0, 1013.25);
    try std.testing.expectApproxEqAbs(indices.dewPointCelsius(25.0, 60.0), dew_point, 0.5);
}

test "mixing ratio recovers from virtual potential temperature" {
    const potential = indices.potentialTemperatureCelsius(25.0, 1013.25);
    const mixing_ratio = indices.mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const virtual_potential = indices.virtualPotentialTemperatureCelsius(25.0, 50.0, 1013.25);
    const recovered = indices.mixingRatioFromVirtualPotentialTemperatureCelsius(virtual_potential, potential);
    try std.testing.expectApproxEqAbs(mixing_ratio, recovered, 1e-9);
}

test "potential temperature recovers from virtual potential temperature" {
    const virtual_potential = indices.virtualPotentialTemperatureCelsius(25.0, 50.0, 1013.25);
    const mixing_ratio = indices.mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const potential = indices.potentialTemperatureFromVirtualPotentialTemperatureCelsius(virtual_potential, mixing_ratio);
    try std.testing.expectApproxEqAbs(indices.potentialTemperatureCelsius(25.0, 1013.25), potential, 1e-9);
}

test "virtual potential temperature from potential temperature" {
    const potential = indices.potentialTemperatureCelsius(25.0, 1013.25);
    const mixing_ratio = indices.mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const virtual_potential = indices.virtualPotentialTemperatureFromPotentialTemperatureCelsius(potential, mixing_ratio);
    try std.testing.expectApproxEqAbs(indices.virtualPotentialTemperatureCelsius(25.0, 50.0, 1013.25), virtual_potential, 1e-9);
}

test "air density is positive and moist air is less dense" {
    const dry = indices.airDensityKgPerCubicMeter(25.0, 0.0, 1013.25);
    const moist = indices.airDensityKgPerCubicMeter(25.0, 80.0, 1013.25);
    try std.testing.expect(moist > 0.0);
    try std.testing.expect(moist < dry);
}

test "virtual temperature recovers from air density" {
    const density = indices.airDensityKgPerCubicMeter(25.0, 50.0, 1013.25);
    const virtual_temp = indices.virtualTemperatureFromDensityCelsius(density, 1013.25);
    try std.testing.expectApproxEqAbs(indices.virtualTemperatureCelsius(25.0, 50.0, 1013.25), virtual_temp, 1e-6);
}

test "pressure altitude is zero at standard sea level" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), indices.pressureAltitudeMeters(1013.25), 1e-9);
}

test "pressure altitude increases as pressure decreases" {
    try std.testing.expect(indices.pressureAltitudeMeters(850.0) > 0.0);
}

test "pressure round trips through altitude" {
    const pressure = 850.0;
    const altitude = indices.pressureAltitudeMeters(pressure);
    try std.testing.expectApproxEqAbs(pressure, indices.pressureFromAltitudeMeters(altitude), 1e-6);
}

test "density altitude increases with temperature" {
    const cool = indices.densityAltitudeMeters(1013.25, 15.0);
    const hot = indices.densityAltitudeMeters(1013.25, 30.0);
    try std.testing.expect(hot > cool);
}

test "temperature recovers from density altitude" {
    const density_altitude = indices.densityAltitudeMeters(1013.25, 25.0);
    try std.testing.expectApproxEqAbs(@as(f64, 25.0), indices.temperatureFromDensityAltitudeCelsius(1013.25, density_altitude), 1e-9);
}

test "pressure recovers from density altitude" {
    const density_altitude = indices.densityAltitudeMeters(850.0, 20.0);
    try std.testing.expectApproxEqAbs(@as(f64, 850.0), indices.pressureFromDensityAltitudeCelsius(20.0, density_altitude), 1e-6);
}
