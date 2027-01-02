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

/// Estimate the mixing ratio in kilograms of water vapor per kilogram of dry air.
pub fn mixingRatioKgPerKg(temp_c: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    const vapor_pressure_hpa = vaporPressureKpa(temp_c, relative_humidity) * 10.0;
    if (pressure_hpa <= 0.0 or pressure_hpa <= vapor_pressure_hpa) return 0.0;
    return 0.621945 * vapor_pressure_hpa / (pressure_hpa - vapor_pressure_hpa);
}

/// Estimate the specific humidity in kilograms of water vapor per kilogram of moist air.
pub fn specificHumidityKgPerKg(temp_c: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioKgPerKg(temp_c, relative_humidity, pressure_hpa);
    return mixing_ratio / (1.0 + mixing_ratio);
}

/// Estimate the virtual temperature in degrees Celsius.
pub fn virtualTemperatureCelsius(temp_c: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioKgPerKg(temp_c, relative_humidity, pressure_hpa);
    const specific_humidity = mixing_ratio / (1.0 + mixing_ratio);
    return (temp_c + 273.15) * (1.0 + 0.608 * specific_humidity) - 273.15;
}

/// Estimate the potential temperature in degrees Celsius.
pub fn potentialTemperatureCelsius(temp_c: f64, pressure_hpa: f64) f64 {
    if (pressure_hpa <= 0.0) return temp_c;
    const temperature_kelvin = temp_c + 273.15;
    return temperature_kelvin * std.math.pow(f64, 1000.0 / pressure_hpa, 0.2854) - 273.15;
}

/// Estimate the virtual potential temperature in degrees Celsius.
pub fn virtualPotentialTemperatureCelsius(temp_c: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    const potential_temperature_kelvin = potentialTemperatureCelsius(temp_c, pressure_hpa) + 273.15;
    const mixing_ratio = mixingRatioKgPerKg(temp_c, relative_humidity, pressure_hpa);
    const specific_humidity = mixing_ratio / (1.0 + mixing_ratio);
    return potential_temperature_kelvin * (1.0 + 0.608 * specific_humidity) - 273.15;
}

/// Estimate the cloud base height in meters from the surface temperature and dew point.
pub fn cloudBaseHeightMeters(temp_c: f64, dew_point_c: f64) f64 {
    const spread = temp_c - dew_point_c;
    if (spread <= 0.0) return 0.0;
    return spread * 125.0;
}

/// Estimate the lifting condensation level temperature in degrees Celsius.
pub fn lclTemperatureCelsius(temp_c: f64, relative_humidity: f64) f64 {
    const temperature_kelvin = temp_c + 273.15;
    const vapor_pressure_hpa = vaporPressureKpa(temp_c, relative_humidity) * 10.0;
    if (vapor_pressure_hpa <= 0.0) return temp_c;
    const denominator = 3.5 * std.math.log(temperature_kelvin) - std.math.log(vapor_pressure_hpa) - 4.805;
    if (denominator <= 0.0) return temp_c;
    return (2840.0 / denominator + 55.0) - 273.15;
}

/// Estimate the frost point in degrees Celsius from air temperature and relative humidity.
pub fn frostPointCelsius(temp_c: f64, relative_humidity: f64) f64 {
    const vapor_pressure_hpa = vaporPressureKpa(temp_c, relative_humidity) * 10.0;
    if (vapor_pressure_hpa <= 0.0) return temp_c;
    const ratio = vapor_pressure_hpa / 6.112;
    if (ratio <= 0.0) return temp_c;
    const log_ratio = std.math.log(ratio);
    const denominator = 22.46 - log_ratio;
    if (denominator == 0.0) return temp_c;
    return 272.62 * log_ratio / denominator;
}

/// Compute the environmental lapse rate in degrees Celsius per kilometer.
pub fn lapseRateCelsiusPerKm(lower_temp_c: f64, upper_temp_c: f64, height_difference_m: f64) f64 {
    if (height_difference_m == 0.0) return 0.0;
    return (lower_temp_c - upper_temp_c) / height_difference_m * 1000.0;
}

/// Estimate relative humidity in percent from air temperature and vapor pressure.
pub fn relativeHumidityFromVaporPressure(temp_c: f64, vapor_pressure_kpa: f64) f64 {
    const saturation_pressure = saturationVaporPressureKpa(temp_c);
    if (saturation_pressure <= 0.0) return 0.0;
    var relative_humidity = 100.0 * vapor_pressure_kpa / saturation_pressure;
    if (relative_humidity < 0.0) relative_humidity = 0.0;
    if (relative_humidity > 100.0) relative_humidity = 100.0;
    return relative_humidity;
}

/// Compute the difference between air temperature and dew point.
pub fn dewPointSpreadCelsius(temp_c: f64, dew_point_c: f64) f64 {
    return temp_c - dew_point_c;
}

/// Estimate a mixing ratio from vapor pressure and total pressure.
pub fn mixingRatioFromVaporPressure(vapor_pressure_hpa: f64, pressure_hpa: f64) f64 {
    if (pressure_hpa <= 0.0 or vapor_pressure_hpa < 0.0 or vapor_pressure_hpa >= pressure_hpa) return 0.0;
    return 0.621945 * vapor_pressure_hpa / (pressure_hpa - vapor_pressure_hpa);
}

/// Estimate vapor pressure from a mixing ratio and total pressure.
pub fn vaporPressureFromMixingRatio(mixing_ratio: f64, pressure_hpa: f64) f64 {
    if (mixing_ratio < 0.0 or pressure_hpa <= 0.0) return 0.0;
    return mixing_ratio * pressure_hpa / (0.621945 + mixing_ratio);
}

/// Estimate specific humidity from vapor pressure and total pressure.
pub fn specificHumidityFromVaporPressure(vapor_pressure_hpa: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioFromVaporPressure(vapor_pressure_hpa, pressure_hpa);
    return mixing_ratio / (1.0 + mixing_ratio);
}

/// Estimate relative humidity from a mixing ratio.
pub fn relativeHumidityFromMixingRatio(mixing_ratio: f64, temp_c: f64, pressure_hpa: f64) f64 {
    const vapor_pressure_kpa = vaporPressureFromMixingRatio(mixing_ratio, pressure_hpa) / 10.0;
    return relativeHumidityFromVaporPressure(temp_c, vapor_pressure_kpa);
}

/// Estimate dew point from vapor pressure in kilopascals.
pub fn dewPointFromVaporPressure(vapor_pressure_kpa: f64) f64 {
    if (vapor_pressure_kpa <= 0.0) return -273.15;
    const ratio = vapor_pressure_kpa / 0.6112;
    if (ratio <= 0.0) return -273.15;
    const log_ratio = std.math.log(ratio);
    const denominator = 17.67 - log_ratio;
    if (denominator == 0.0) return -273.15;
    return 243.5 * log_ratio / denominator;
}

/// Convert specific humidity to a mixing ratio.
pub fn mixingRatioFromSpecificHumidity(specific_humidity: f64) f64 {
    if (specific_humidity < 0.0 or specific_humidity >= 1.0) return 0.0;
    return specific_humidity / (1.0 - specific_humidity);
}

/// Estimate virtual temperature from air temperature and a mixing ratio.
pub fn virtualTemperatureFromMixingRatio(temp_c: f64, mixing_ratio: f64) f64 {
    if (mixing_ratio < 0.0) return temp_c;
    const specific_humidity = mixing_ratio / (1.0 + mixing_ratio);
    return (temp_c + 273.15) * (1.0 + 0.608 * specific_humidity) - 273.15;
}

/// Recover an air temperature in degrees Celsius from a virtual temperature and mixing ratio.
pub fn temperatureFromVirtualTemperatureCelsius(virtual_temp_c: f64, mixing_ratio: f64) f64 {
    if (mixing_ratio < 0.0) return virtual_temp_c;
    const specific_humidity = mixing_ratio / (1.0 + mixing_ratio);
    const factor = 1.0 + 0.608 * specific_humidity;
    if (factor <= 0.0) return virtual_temp_c;
    return (virtual_temp_c + 273.15) / factor - 273.15;
}

/// Estimate relative humidity in percent from an air temperature and virtual temperature.
pub fn relativeHumidityFromVirtualTemperatureCelsius(temp_c: f64, virtual_temp_c: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioFromVirtualTemperatureCelsius(virtual_temp_c, temp_c);
    return relativeHumidityFromMixingRatio(mixing_ratio, temp_c, pressure_hpa);
}

/// Estimate a dew point in degrees Celsius from an air temperature and virtual temperature.
pub fn dewPointFromVirtualTemperatureCelsius(virtual_temp_c: f64, temp_c: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioFromVirtualTemperatureCelsius(virtual_temp_c, temp_c);
    const vapor_pressure_hpa = vaporPressureFromMixingRatio(mixing_ratio, pressure_hpa);
    return dewPointFromVaporPressure(vapor_pressure_hpa / 10.0);
}

/// Estimate a mixing ratio from virtual and potential temperatures.
pub fn mixingRatioFromVirtualPotentialTemperatureCelsius(virtual_potential_temp_c: f64, potential_temp_c: f64) f64 {
    const virtual_potential_kelvin = virtual_potential_temp_c + 273.15;
    const potential_kelvin = potential_temp_c + 273.15;
    if (potential_kelvin <= 0.0) return 0.0;
    const ratio = virtual_potential_kelvin / potential_kelvin;
    var specific_humidity = (ratio - 1.0) / 0.608;
    if (specific_humidity <= 0.0) return 0.0;
    if (specific_humidity >= 1.0) return 0.0;
    return specific_humidity / (1.0 - specific_humidity);
}

/// Recover a potential temperature in degrees Celsius from a virtual potential temperature and mixing ratio.
pub fn potentialTemperatureFromVirtualPotentialTemperatureCelsius(virtual_potential_temp_c: f64, mixing_ratio: f64) f64 {
    if (mixing_ratio < 0.0) return virtual_potential_temp_c;
    const specific_humidity = mixing_ratio / (1.0 + mixing_ratio);
    const factor = 1.0 + 0.608 * specific_humidity;
    if (factor <= 0.0) return virtual_potential_temp_c;
    return (virtual_potential_temp_c + 273.15) / factor - 273.15;
}

/// Estimate a virtual potential temperature in degrees Celsius from a potential temperature and mixing ratio.
pub fn virtualPotentialTemperatureFromPotentialTemperatureCelsius(potential_temp_c: f64, mixing_ratio: f64) f64 {
    if (mixing_ratio < 0.0) return potential_temp_c;
    const specific_humidity = mixing_ratio / (1.0 + mixing_ratio);
    return (potential_temp_c + 273.15) * (1.0 + 0.608 * specific_humidity) - 273.15;
}

/// Estimate moist air density in kilograms per cubic meter.
pub fn airDensityKgPerCubicMeter(temp_c: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    if (pressure_hpa <= 0.0) return 0.0;
    const virtual_temp_k = virtualTemperatureCelsius(temp_c, relative_humidity, pressure_hpa) + 273.15;
    if (virtual_temp_k <= 0.0) return 0.0;
    return pressure_hpa * 100.0 / (287.058 * virtual_temp_k);
}

/// Estimate dry air density in kilograms per cubic meter.
pub fn dryAirDensityKgPerCubicMeter(temp_c: f64, pressure_hpa: f64) f64 {
    if (pressure_hpa <= 0.0 or temp_c <= -273.15) return 0.0;
    return pressure_hpa * 100.0 / (287.058 * (temp_c + 273.15));
}

/// Recover a virtual temperature in degrees Celsius from an air density.
pub fn virtualTemperatureFromDensityCelsius(density_kg_per_m3: f64, pressure_hpa: f64) f64 {
    if (density_kg_per_m3 <= 0.0 or pressure_hpa <= 0.0) return 0.0;
    const temp_k = pressure_hpa * 100.0 / (287.058 * density_kg_per_m3);
    return temp_k - 273.15;
}

/// Estimate pressure altitude in meters from a station pressure.
pub fn pressureAltitudeMeters(pressure_hpa: f64) f64 {
    if (pressure_hpa <= 0.0) return 0.0;
    return 44330.0 * (1.0 - std.math.pow(f64, pressure_hpa / 1013.25, 0.1903));
}

/// Estimate station pressure in hectopascals from a pressure altitude.
pub fn pressureFromAltitudeMeters(altitude_m: f64) f64 {
    const ratio = 1.0 - altitude_m / 44330.0;
    if (ratio <= 0.0) return 0.0;
    return 1013.25 * std.math.pow(f64, ratio, 1.0 / 0.1903);
}

/// Estimate density altitude in meters from pressure and air temperature.
pub fn densityAltitudeMeters(pressure_hpa: f64, temp_c: f64) f64 {
    const pressure_altitude = pressureAltitudeMeters(pressure_hpa);
    const standard_temp_c = 15.0 - 0.0065 * pressure_altitude;
    return pressure_altitude + (temp_c - standard_temp_c) / 0.0065;
}

/// Recover an air temperature in degrees Celsius from a moist air density.
pub fn temperatureFromAirDensityCelsius(density_kg_per_m3: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    if (density_kg_per_m3 <= 0.0 or pressure_hpa <= 0.0) return 0.0;
    const target_virtual_c = virtualTemperatureFromDensityCelsius(density_kg_per_m3, pressure_hpa);
    var low = target_virtual_c - 50.0;
    var high = target_virtual_c + 1.0;

    var guard: usize = 0;
    while (virtualTemperatureCelsius(high, relative_humidity, pressure_hpa) < target_virtual_c and guard < 100) : (guard += 1) {
        high += 25.0;
    }
    guard = 0;
    while (virtualTemperatureCelsius(low, relative_humidity, pressure_hpa) > target_virtual_c and guard < 100) : (guard += 1) {
        low -= 25.0;
    }

    var i: usize = 0;
    while (i < 100) : (i += 1) {
        const mid = (low + high) * 0.5;
        if (virtualTemperatureCelsius(mid, relative_humidity, pressure_hpa) > target_virtual_c) {
            high = mid;
        } else {
            low = mid;
        }
    }
    return (low + high) * 0.5;
}

/// Recover a station pressure in hectopascals from a moist air density and temperature.
pub fn pressureFromAirDensityCelsius(temp_c: f64, relative_humidity: f64, density_kg_per_m3: f64) f64 {
    if (density_kg_per_m3 <= 0.0 or temp_c <= -273.15) return 0.0;
    const temp_k = temp_c + 273.15;
    const vapor_pressure_hpa = vaporPressureKpa(temp_c, relative_humidity) * 10.0;
    const a = density_kg_per_m3 * 287.058 * temp_k / 100.0;
    const coupling = 0.608 * 0.621945;
    const discriminant = (vapor_pressure_hpa + a) * (vapor_pressure_hpa + a) -
        4.0 * a * vapor_pressure_hpa * (1.0 - coupling);
    if (discriminant < 0.0) return 0.0;
    const pressure = (vapor_pressure_hpa + a + std.math.sqrt(discriminant)) / 2.0;
    if (pressure <= vapor_pressure_hpa) return 0.0;
    return pressure;
}

/// Recover an air temperature in degrees Celsius from a dry air density.
pub fn temperatureFromDryAirDensityCelsius(density_kg_per_m3: f64, pressure_hpa: f64) f64 {
    if (density_kg_per_m3 <= 0.0 or pressure_hpa <= 0.0) return 0.0;
    return pressure_hpa * 100.0 / (287.058 * density_kg_per_m3) - 273.15;
}

/// Recover a station pressure in hectopascals from a dry air density and temperature.
pub fn pressureFromDryAirDensityCelsius(temp_c: f64, density_kg_per_m3: f64) f64 {
    if (density_kg_per_m3 <= 0.0 or temp_c <= -273.15) return 0.0;
    return density_kg_per_m3 * 287.058 * (temp_c + 273.15) / 100.0;
}

/// Recover relative humidity in percent from a moist air density.
pub fn relativeHumidityFromAirDensityCelsius(temp_c: f64, density_kg_per_m3: f64, pressure_hpa: f64) f64 {
    if (density_kg_per_m3 <= 0.0 or pressure_hpa <= 0.0 or temp_c <= -273.15) return 0.0;
    const virtual_temp_c = virtualTemperatureFromDensityCelsius(density_kg_per_m3, pressure_hpa);
    const temp_k = temp_c + 273.15;
    const virtual_temp_k = virtual_temp_c + 273.15;
    if (temp_k <= 0.0) return 0.0;
    var mixing_ratio = (virtual_temp_k / temp_k - 1.0) / 0.608;
    if (mixing_ratio <= 0.0) return 0.0;
    if (mixing_ratio > 100.0) mixing_ratio = 100.0;
    const vapor_pressure_hpa = mixing_ratio * pressure_hpa / (0.621945 + mixing_ratio);
    const saturation_hpa = saturationVaporPressureKpa(temp_c) * 10.0;
    if (saturation_hpa <= 0.0) return 0.0;
    var relative_humidity = 100.0 * vapor_pressure_hpa / saturation_hpa;
    if (relative_humidity < 0.0) relative_humidity = 0.0;
    if (relative_humidity > 100.0) relative_humidity = 100.0;
    return relative_humidity;
}

/// Alias for temperatureFromAirDensityCelsius.
pub fn temperatureFromMoistAirDensityCelsius(density_kg_per_m3: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    return temperatureFromAirDensityCelsius(density_kg_per_m3, relative_humidity, pressure_hpa);
}

/// Alias for pressureFromAirDensityCelsius.
pub fn pressureFromMoistAirDensityCelsius(temp_c: f64, relative_humidity: f64, density_kg_per_m3: f64) f64 {
    return pressureFromAirDensityCelsius(temp_c, relative_humidity, density_kg_per_m3);
}

/// Alias for temperatureFromDryAirDensityCelsius.
pub fn dryAirTemperatureFromDensityCelsius(density_kg_per_m3: f64, pressure_hpa: f64) f64 {
    return temperatureFromDryAirDensityCelsius(density_kg_per_m3, pressure_hpa);
}

/// Alias for pressureFromDryAirDensityCelsius.
pub fn dryAirPressureFromDensityCelsius(temp_c: f64, density_kg_per_m3: f64) f64 {
    return pressureFromDryAirDensityCelsius(temp_c, density_kg_per_m3);
}

/// Recover an air temperature in degrees Celsius from a density altitude.
pub fn temperatureFromDensityAltitudeCelsius(pressure_hpa: f64, density_altitude_m: f64) f64 {
    const pressure_altitude = pressureAltitudeMeters(pressure_hpa);
    const standard_temp_c = 15.0 - 0.0065 * pressure_altitude;
    return standard_temp_c + (density_altitude_m - pressure_altitude) * 0.0065;
}

/// Recover a station pressure in hectopascals from a density altitude.
pub fn pressureFromDensityAltitudeCelsius(temp_c: f64, density_altitude_m: f64) f64 {
    const pressure_altitude = (density_altitude_m - (temp_c - 15.0) / 0.0065) / 2.0;
    if (pressure_altitude <= 0.0) return 0.0;
    return pressureFromAltitudeMeters(pressure_altitude);
}

test "dry air density round trips through temperature and pressure" {
    const density = dryAirDensityKgPerCubicMeter(25.0, 1013.25);
    try std.testing.expectApproxEqAbs(@as(f64, 25.0), temperatureFromDryAirDensityCelsius(density, 1013.25), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 1013.25), pressureFromDryAirDensityCelsius(25.0, density), 1e-6);
}

test "moist air pressure recovers from density" {
    const density = airDensityKgPerCubicMeter(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(@as(f64, 1013.25), pressureFromAirDensityCelsius(25.0, 50.0, density), 1e-6);
}

test "moist air temperature recovers from density" {
    const density = airDensityKgPerCubicMeter(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(@as(f64, 25.0), temperatureFromAirDensityCelsius(density, 50.0, 1013.25), 1e-6);
}

test "relative humidity recovers from moist air density" {
    const density = airDensityKgPerCubicMeter(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(@as(f64, 50.0), relativeHumidityFromAirDensityCelsius(25.0, density, 1013.25), 1e-6);
}

/// Compute the K index from 850, 700, and 500 hPa temperatures and dew points.
pub fn kIndexCelsius(t850_c: f64, t700_c: f64, t500_c: f64, dew850_c: f64, dew700_c: f64) f64 {
    return (t850_c - t500_c) + dew850_c - (t700_c - dew700_c);
}

/// Compute the vertical totals component of the total totals index.
pub fn verticalTotalsCelsius(lower_temp_c: f64, upper_temp_c: f64) f64 {
    return lower_temp_c - upper_temp_c;
}

/// Compute the cross totals component of the total totals index.
pub fn crossTotalsCelsius(dew_point_c: f64, upper_temp_c: f64) f64 {
    return dew_point_c - upper_temp_c;
}

/// Compute the total totals index.
pub fn totalTotalsIndexCelsius(t850_c: f64, t500_c: f64, dew850_c: f64) f64 {
    return (t850_c - t500_c) + (dew850_c - t500_c);
}

/// Compute the lifted index as environment temperature minus parcel temperature.
pub fn liftedIndexCelsius(environment_temp_c: f64, parcel_temp_c: f64) f64 {
    return environment_temp_c - parcel_temp_c;
}

/// Estimate the equivalent potential temperature in degrees Celsius.
pub fn equivalentPotentialTemperatureCelsius(temp_c: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    const potential_temperature_kelvin = potentialTemperatureCelsius(temp_c, pressure_hpa) + 273.15;
    const mixing_ratio = mixingRatioKgPerKg(temp_c, relative_humidity, pressure_hpa);
    const temperature_kelvin = temp_c + 273.15;
    if (temperature_kelvin <= 0.0) return temp_c;
    const equivalent_kelvin = potential_temperature_kelvin * std.math.exp(2500000.0 * mixing_ratio / (1004.0 * temperature_kelvin));
    return equivalent_kelvin - 273.15;
}

/// Recover vapor pressure in kilopascals from a dew point.
pub fn vaporPressureFromDewPointKpa(dew_point_c: f64) f64 {
    return saturationVaporPressureKpa(dew_point_c);
}

/// Estimate absolute humidity from a dew point and air temperature.
pub fn absoluteHumidityFromDewPointGramsPerCubicMeter(temp_c: f64, dew_point_c: f64) f64 {
    const vapor_pressure_hpa = saturationVaporPressureKpa(dew_point_c) * 10.0;
    return vapor_pressure_hpa * 100.0 * 2.1674 / (273.15 + temp_c);
}

/// Estimate a mixing ratio from a dew point and total pressure.
pub fn mixingRatioFromDewPointKgPerKg(dew_point_c: f64, pressure_hpa: f64) f64 {
    const vapor_pressure_hpa = saturationVaporPressureKpa(dew_point_c) * 10.0;
    return mixingRatioFromVaporPressure(vapor_pressure_hpa, pressure_hpa);
}

/// Estimate specific humidity from a dew point and total pressure.
pub fn specificHumidityFromDewPointKgPerKg(dew_point_c: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioFromDewPointKgPerKg(dew_point_c, pressure_hpa);
    return mixing_ratio / (1.0 + mixing_ratio);
}

/// Recover a dew point from a mixing ratio and total pressure.
pub fn dewPointFromMixingRatioCelsius(mixing_ratio: f64, pressure_hpa: f64) f64 {
    const vapor_pressure_hpa = vaporPressureFromMixingRatio(mixing_ratio, pressure_hpa);
    return dewPointFromVaporPressure(vapor_pressure_hpa / 10.0);
}

/// Recover relative humidity from an absolute humidity and air temperature.
pub fn relativeHumidityFromAbsoluteHumidity(temp_c: f64, absolute_humidity: f64) f64 {
    const vapor_pressure_kpa = absolute_humidity * (temp_c + 273.15) / 2167.4;
    return relativeHumidityFromVaporPressure(temp_c, vapor_pressure_kpa);
}

/// Recover a mixing ratio from an absolute humidity, air temperature, and total pressure.
pub fn mixingRatioFromAbsoluteHumidityKgPerKg(absolute_humidity: f64, temp_c: f64, pressure_hpa: f64) f64 {
    const vapor_pressure_kpa = absolute_humidity * (temp_c + 273.15) / 2167.4;
    return mixingRatioFromVaporPressure(vapor_pressure_kpa * 10.0, pressure_hpa);
}

/// Recover specific humidity from an absolute humidity, air temperature, and total pressure.
pub fn specificHumidityFromAbsoluteHumidityKgPerKg(absolute_humidity: f64, temp_c: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioFromAbsoluteHumidityKgPerKg(absolute_humidity, temp_c, pressure_hpa);
    return mixing_ratio / (1.0 + mixing_ratio);
}

/// Compute the Australian apparent temperature in degrees Celsius.
pub fn australianApparentTemperatureCelsius(temp_c: f64, relative_humidity: f64, wind_kmh: f64) f64 {
    const vapor_pressure_hpa = vaporPressureKpa(temp_c, relative_humidity) * 10.0;
    const wind_ms = if (wind_kmh < 0.0) 0.0 else wind_kmh / 3.6;
    return temp_c + 0.33 * vapor_pressure_hpa - 0.70 * wind_ms - 4.0;
}

/// Choose an apparent temperature in degrees Fahrenheit based on current conditions.
pub fn apparentTemperatureFahrenheit(temp_f: f64, relative_humidity: f64, wind_mph: f64) f64 {
    if (temp_f >= 80.0) return heatIndexFahrenheit(temp_f, relative_humidity);
    if (temp_f <= 50.0) return windChillFahrenheit(temp_f, wind_mph);
    return temp_f;
}

/// Recover an air temperature from a potential temperature and pressure.
pub fn temperatureFromPotentialTemperatureCelsius(potential_temp_c: f64, pressure_hpa: f64) f64 {
    if (pressure_hpa <= 0.0) return potential_temp_c;
    const potential_kelvin = potential_temp_c + 273.15;
    const temperature_kelvin = potential_kelvin * std.math.pow(f64, pressure_hpa / 1000.0, 0.2854);
    return temperature_kelvin - 273.15;
}

/// Recover a pressure from an air temperature and potential temperature.
pub fn pressureFromPotentialTemperatureCelsius(temp_c: f64, potential_temp_c: f64) f64 {
    const temperature_kelvin = temp_c + 273.15;
    const potential_kelvin = potential_temp_c + 273.15;
    if (temperature_kelvin <= 0.0 or potential_kelvin <= 0.0) return 0.0;
    return 1000.0 * std.math.pow(f64, temperature_kelvin / potential_kelvin, 1.0 / 0.2854);
}

/// Recover a virtual temperature from a specific humidity and air temperature.
pub fn virtualTemperatureFromSpecificHumidityCelsius(temp_c: f64, specific_humidity: f64) f64 {
    var q = specific_humidity;
    if (q < 0.0) q = 0.0;
    if (q > 1.0) q = 1.0;
    return (temp_c + 273.15) * (1.0 + 0.608 * q) - 273.15;
}

/// Recover a mixing ratio from a virtual temperature and air temperature.
pub fn mixingRatioFromVirtualTemperatureCelsius(virtual_temp_c: f64, temp_c: f64) f64 {
    const temperature_kelvin = temp_c + 273.15;
    const virtual_temperature_kelvin = virtual_temp_c + 273.15;
    if (temperature_kelvin <= 0.0) return 0.0;
    var specific_humidity = (virtual_temperature_kelvin / temperature_kelvin - 1.0) / 0.608;
    if (specific_humidity <= 0.0) return 0.0;
    if (specific_humidity >= 1.0) return 0.0;
    return specific_humidity / (1.0 - specific_humidity);
}

/// Convert a specific humidity to a specific humidity from a mixing ratio.
pub fn specificHumidityFromMixingRatio(mixing_ratio: f64) f64 {
    if (mixing_ratio < 0.0) return 0.0;
    return mixing_ratio / (1.0 + mixing_ratio);
}

/// Recover absolute humidity in grams per cubic meter from a vapor pressure.
pub fn absoluteHumidityFromVaporPressureGramsPerCubicMeter(temp_c: f64, vapor_pressure_kpa: f64) f64 {
    if (temp_c <= -273.15 or vapor_pressure_kpa <= 0.0) return 0.0;
    return vapor_pressure_kpa * 2167.4 / (temp_c + 273.15);
}

/// Recover vapor pressure in kilopascals from an absolute humidity.
pub fn vaporPressureFromAbsoluteHumidityKpa(temp_c: f64, absolute_humidity: f64) f64 {
    if (temp_c <= -273.15 or absolute_humidity <= 0.0) return 0.0;
    return absolute_humidity * (temp_c + 273.15) / 2167.4;
}

/// Recover absolute humidity in grams per cubic meter from a mixing ratio.
pub fn absoluteHumidityFromMixingRatioGramsPerCubicMeter(temp_c: f64, mixing_ratio: f64, pressure_hpa: f64) f64 {
    const vapor_pressure_kpa = vaporPressureFromMixingRatio(mixing_ratio, pressure_hpa) / 10.0;
    return absoluteHumidityFromVaporPressureGramsPerCubicMeter(temp_c, vapor_pressure_kpa);
}

/// Recover a specific humidity from a virtual temperature and air temperature.
pub fn specificHumidityFromVirtualTemperatureCelsius(virtual_temp_c: f64, temp_c: f64) f64 {
    const temp_k = temp_c + 273.15;
    if (temp_k <= 0.0) return 0.0;
    const virtual_k = virtual_temp_c + 273.15;
    var specific_humidity = (virtual_k / temp_k - 1.0) / 0.608;
    if (specific_humidity < 0.0) specific_humidity = 0.0;
    if (specific_humidity > 1.0) specific_humidity = 1.0;
    return specific_humidity;
}

/// Recover a virtual temperature in degrees Celsius from a dew point.
pub fn virtualTemperatureFromDewPointCelsius(temp_c: f64, dew_point_c: f64, pressure_hpa: f64) f64 {
    const relative_humidity = relativeHumidityFromDewPoint(temp_c, dew_point_c);
    return virtualTemperatureCelsius(temp_c, relative_humidity, pressure_hpa);
}

/// Alias for mixingRatioKgPerKg using relative-humidity wording.
pub fn mixingRatioFromRelativeHumidityKgPerKg(temp_c: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    return mixingRatioKgPerKg(temp_c, relative_humidity, pressure_hpa);
}

/// Alias for virtualTemperatureCelsius using relative-humidity wording.
pub fn virtualTemperatureFromRelativeHumidityCelsius(temp_c: f64, relative_humidity: f64, pressure_hpa: f64) f64 {
    return virtualTemperatureCelsius(temp_c, relative_humidity, pressure_hpa);
}

/// Recover moist air density in kilograms per cubic meter from a virtual temperature.
pub fn airDensityFromVirtualTemperatureCelsius(virtual_temp_c: f64, pressure_hpa: f64) f64 {
    if (pressure_hpa <= 0.0) return 0.0;
    const temp_k = virtual_temp_c + 273.15;
    if (temp_k <= 0.0) return 0.0;
    return pressure_hpa * 100.0 / (287.058 * temp_k);
}

/// Recover a dew point in degrees Celsius from a specific humidity.
pub fn dewPointFromSpecificHumidityCelsius(specific_humidity: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioFromSpecificHumidity(specific_humidity);
    return dewPointFromMixingRatioCelsius(mixing_ratio, pressure_hpa);
}

/// Recover vapor pressure in kilopascals from a specific humidity.
pub fn vaporPressureFromSpecificHumidityKpa(specific_humidity: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioFromSpecificHumidity(specific_humidity);
    return vaporPressureFromMixingRatio(mixing_ratio, pressure_hpa) / 10.0;
}

/// Recover relative humidity in percent from a specific humidity.
pub fn relativeHumidityFromSpecificHumidity(temp_c: f64, specific_humidity: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioFromSpecificHumidity(specific_humidity);
    return relativeHumidityFromMixingRatio(mixing_ratio, temp_c, pressure_hpa);
}

/// Recover absolute humidity in grams per cubic meter from a specific humidity.
pub fn absoluteHumidityFromSpecificHumidityGramsPerCubicMeter(temp_c: f64, specific_humidity: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioFromSpecificHumidity(specific_humidity);
    return absoluteHumidityFromMixingRatioGramsPerCubicMeter(temp_c, mixing_ratio, pressure_hpa);
}

/// Alias for absoluteHumidityGramsPerCubicMeter using relative-humidity wording.
pub fn absoluteHumidityFromRelativeHumidityGramsPerCubicMeter(temp_c: f64, relative_humidity: f64) f64 {
    return absoluteHumidityGramsPerCubicMeter(temp_c, relative_humidity);
}

test "specific humidity round trips through mixing ratio" {
    const mixing_ratio = mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const specific_humidity = specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(specific_humidity, specificHumidityFromMixingRatio(mixing_ratio), 1e-12);
}

test "absolute humidity round trips through vapor pressure" {
    const vapor_pressure_kpa = vaporPressureKpa(25.0, 50.0);
    const absolute_humidity = absoluteHumidityGramsPerCubicMeter(25.0, 50.0);
    try std.testing.expectApproxEqAbs(absolute_humidity, absoluteHumidityFromVaporPressureGramsPerCubicMeter(25.0, vapor_pressure_kpa), 1e-9);
}

test "vapor pressure round trips through absolute humidity" {
    const absolute_humidity = absoluteHumidityGramsPerCubicMeter(25.0, 50.0);
    const vapor_pressure_kpa = vaporPressureKpa(25.0, 50.0);
    try std.testing.expectApproxEqAbs(vapor_pressure_kpa, vaporPressureFromAbsoluteHumidityKpa(25.0, absolute_humidity), 1e-9);
}

test "absolute humidity round trips through mixing ratio" {
    const mixing_ratio = mixingRatioKgPerKg(25.0, 50.0, 1013.25);
    const absolute_humidity = absoluteHumidityGramsPerCubicMeter(25.0, 50.0);
    try std.testing.expectApproxEqAbs(absolute_humidity, absoluteHumidityFromMixingRatioGramsPerCubicMeter(25.0, mixing_ratio, 1013.25), 1e-6);
}

test "specific humidity recovers from virtual temperature" {
    const specific_humidity = specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    const virtual_temperature = virtualTemperatureCelsius(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(specific_humidity, specificHumidityFromVirtualTemperatureCelsius(virtual_temperature, 25.0), 1e-9);
}

test "virtual temperature recovers from dew point" {
    const virtual_temperature = virtualTemperatureCelsius(25.0, 50.0, 1013.25);
    const dew_point = dewPointCelsius(25.0, 50.0);
    try std.testing.expectApproxEqAbs(virtual_temperature, virtualTemperatureFromDewPointCelsius(25.0, dew_point, 1013.25), 1e-9);
}

test "mixing ratio alias matches" {
    try std.testing.expectApproxEqAbs(mixingRatioKgPerKg(25.0, 50.0, 1013.25), mixingRatioFromRelativeHumidityKgPerKg(25.0, 50.0, 1013.25), 0.0);
}

test "air density round trips through virtual temperature" {
    const virtual_temperature = virtualTemperatureCelsius(25.0, 50.0, 1013.25);
    const density = airDensityKgPerCubicMeter(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(density, airDensityFromVirtualTemperatureCelsius(virtual_temperature, 1013.25), 1e-6);
}

test "dew point round trips through specific humidity" {
    const specific_humidity = specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    const dew_point = dewPointCelsius(25.0, 50.0);
    try std.testing.expectApproxEqAbs(dew_point, dewPointFromSpecificHumidityCelsius(specific_humidity, 1013.25), 0.5);
}

test "relative humidity round trips through specific humidity" {
    const specific_humidity = specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    try std.testing.expectApproxEqAbs(@as(f64, 50.0), relativeHumidityFromSpecificHumidity(25.0, specific_humidity, 1013.25), 1e-6);
}

test "vapor pressure round trips through specific humidity" {
    const specific_humidity = specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    const vapor_pressure_kpa = vaporPressureKpa(25.0, 50.0);
    try std.testing.expectApproxEqAbs(vapor_pressure_kpa, vaporPressureFromSpecificHumidityKpa(specific_humidity, 1013.25), 1e-6);
}

test "absolute humidity round trips through specific humidity" {
    const specific_humidity = specificHumidityKgPerKg(25.0, 50.0, 1013.25);
    const absolute_humidity = absoluteHumidityGramsPerCubicMeter(25.0, 50.0);
    try std.testing.expectApproxEqAbs(absolute_humidity, absoluteHumidityFromSpecificHumidityGramsPerCubicMeter(25.0, specific_humidity, 1013.25), 1e-6);
}

test "absolute humidity alias matches" {
    try std.testing.expectApproxEqAbs(absoluteHumidityGramsPerCubicMeter(25.0, 50.0), absoluteHumidityFromRelativeHumidityGramsPerCubicMeter(25.0, 50.0), 0.0);
}
