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

/// Convert hectopascals to inches of water column.
pub fn hectopascalsToInchesOfWater(hpa: f64) f64 {
    return hpa * 0.401463133;
}

/// Convert inches of water column to hectopascals.
pub fn inchesOfWaterToHectopascals(inh2o: f64) f64 {
    return inh2o / 0.401463133;
}

/// Convert hectopascals to millimeters of water column.
pub fn hectopascalsToMillimetersOfWater(hpa: f64) f64 {
    return hpa * 10.19716213;
}

/// Convert millimeters of water column to hectopascals.
pub fn millimetersOfWaterToHectopascals(mmh2o: f64) f64 {
    return mmh2o / 10.19716213;
}

/// Convert hectopascals to centimeters of water column.
pub fn hectopascalsToCentimetersOfWater(hpa: f64) f64 {
    return hpa * 1.019716213;
}

/// Convert centimeters of water column to hectopascals.
pub fn centimetersOfWaterToHectopascals(cmh2o: f64) f64 {
    return cmh2o / 1.019716213;
}

/// Estimate pressure altitude in feet from a station pressure in hectopascals.
pub fn pressureAltitudeFeet(pressure_hpa: f64) f64 {
    return 145366.45 * (1.0 - std.math.pow(f64, pressure_hpa / 1013.25, 0.190284));
}

/// Estimate pressure altitude in meters from a station pressure in hectopascals.
pub fn pressureAltitudeMeters(pressure_hpa: f64) f64 {
    return pressureAltitudeFeet(pressure_hpa) * 0.3048;
}

/// Estimate density altitude in feet from pressure and temperature.
pub fn densityAltitudeFeet(pressure_hpa: f64, temperature_c: f64) f64 {
    const pressure_altitude = pressureAltitudeFeet(pressure_hpa);
    const standard_temperature_c = 15.0 - 0.0019812 * pressure_altitude;
    return pressure_altitude + 120.0 * (temperature_c - standard_temperature_c);
}

/// Estimate density altitude in meters from pressure and temperature.
pub fn densityAltitudeMeters(pressure_hpa: f64, temperature_c: f64) f64 {
    return densityAltitudeFeet(pressure_hpa, temperature_c) * 0.3048;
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

/// Standard atmosphere temperature in degrees Celsius at an altitude in meters.
pub fn standardTemperatureCelsiusAtAltitude(altitude_m: f64) f64 {
    return 15.0 - 0.0065 * altitude_m;
}

/// Standard atmosphere temperature in kelvin at an altitude in meters.
pub fn standardTemperatureKelvinAtAltitude(altitude_m: f64) f64 {
    return standardTemperatureCelsiusAtAltitude(altitude_m) + 273.15;
}

/// Standard atmosphere air density in kilograms per cubic meter at an altitude in meters.
pub fn standardAirDensityAtAltitude(altitude_m: f64) f64 {
    const pressure = pressureAtAltitude(1013.25, altitude_m);
    const temperature = standardTemperatureKelvinAtAltitude(altitude_m);
    if (temperature <= 0.0) return 0.0;
    return pressure * 100.0 / (287.058 * temperature);
}

/// Estimate dry air density in kilograms per cubic meter from pressure and temperature.
pub fn airDensity(pressure_hpa: f64, temperature_c: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0) return 0.0;
    return pressure_hpa * 100.0 / (287.058 * temperature_k);
}

/// Estimate the atmospheric scale height in meters for a given temperature.
pub fn scaleHeightMeters(temperature_c: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0) return 0.0;
    const gas_constant_dry_air: f64 = 287.058;
    const gravity: f64 = 9.80665;
    return gas_constant_dry_air * temperature_k / gravity;
}

/// Estimate the height difference in meters between two pressure levels using the
/// hypsometric equation and a mean layer temperature in degrees Celsius.
pub fn hypsometricHeightMeters(p_bottom_hpa: f64, p_top_hpa: f64, mean_temperature_c: f64) f64 {
    if (p_bottom_hpa <= 0.0 or p_top_hpa <= 0.0 or p_bottom_hpa <= p_top_hpa) return 0.0;
    const mean_temperature_k = mean_temperature_c + 273.15;
    if (mean_temperature_k <= 0.0) return 0.0;
    const gas_constant_dry_air: f64 = 287.058;
    const gravity: f64 = 9.80665;
    const scale_height = gas_constant_dry_air * mean_temperature_k / gravity;
    return scale_height * @log(p_bottom_hpa / p_top_hpa);
}

/// Saturation vapor pressure in hectopascals at a temperature in degrees Celsius,
/// using the Tetens formula.
pub fn saturationVaporPressureHpa(temperature_c: f64) f64 {
    if (temperature_c <= -237.3) return 0.0;
    const exponent = (17.27 * temperature_c) / (temperature_c + 237.3);
    return 6.1078 * std.math.exp(exponent);
}

/// Vapor pressure in hectopascals from temperature and relative humidity.
pub fn vaporPressureFromRelativeHumidityHpa(temperature_c: f64, relative_humidity_percent: f64) f64 {
    return saturationVaporPressureHpa(temperature_c) * relative_humidity_percent / 100.0;
}

/// Relative humidity in percent from temperature and vapor pressure.
pub fn relativeHumidityFromVaporPressurePercent(temperature_c: f64, vapor_pressure_hpa: f64) f64 {
    const saturation = saturationVaporPressureHpa(temperature_c);
    if (saturation <= 0.0) return 0.0;
    return 100.0 * vapor_pressure_hpa / saturation;
}

/// Dew point in degrees Celsius from a vapor pressure in hectopascals.
pub fn dewPointFromVaporPressureCelsius(vapor_pressure_hpa: f64) f64 {
    if (vapor_pressure_hpa <= 0.0) return 0.0;
    const ln_ratio = @log(vapor_pressure_hpa / 6.1078);
    const denominator = 17.27 - ln_ratio;
    if (denominator == 0.0) return 0.0;
    return 237.3 * ln_ratio / denominator;
}

/// Dew point in degrees Celsius from temperature and relative humidity.
pub fn dewPointFromRelativeHumidityCelsius(temperature_c: f64, relative_humidity_percent: f64) f64 {
    const vapor_pressure = vaporPressureFromRelativeHumidityHpa(temperature_c, relative_humidity_percent);
    return dewPointFromVaporPressureCelsius(vapor_pressure);
}

/// Absolute humidity in grams per cubic meter from temperature and relative humidity.
pub fn absoluteHumidityGramsPerCubicMeter(temperature_c: f64, relative_humidity_percent: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0) return 0.0;
    const vapor_pressure = vaporPressureFromRelativeHumidityHpa(temperature_c, relative_humidity_percent);
    return 216.7 * vapor_pressure / temperature_k;
}

/// Mixing ratio in grams per kilogram from pressure, temperature, and relative humidity.
pub fn mixingRatioGramsPerKilogram(pressure_hpa: f64, temperature_c: f64, relative_humidity_percent: f64) f64 {
    const vapor_pressure = vaporPressureFromRelativeHumidityHpa(temperature_c, relative_humidity_percent);
    if (pressure_hpa <= 0.0 or pressure_hpa <= vapor_pressure) return 0.0;
    return 1000.0 * 0.621945 * vapor_pressure / (pressure_hpa - vapor_pressure);
}

/// Approximate lifting condensation level in meters from temperature and dew point.
pub fn liftingCondensationLevelMeters(temperature_c: f64, dew_point_c: f64) f64 {
    const difference = temperature_c - dew_point_c;
    if (difference < 0.0) return 0.0;
    return 125.0 * difference;
}

/// Approximate wet-bulb temperature in degrees Celsius from temperature and relative humidity.
pub fn wetBulbTemperatureCelsius(temperature_c: f64, relative_humidity_percent: f64) f64 {
    const t = temperature_c;
    const rh = relative_humidity_percent;
    return t * std.math.atan(0.151977 * std.math.sqrt(rh + 8.313649)) +
        std.math.atan(t + rh) -
        std.math.atan(rh - 1.676331) +
        0.00391838 * std.math.pow(f64, rh, 1.5) * std.math.atan(0.023101 * rh) -
        4.686035;
}

/// Difference between air temperature and dew point in degrees Celsius.
pub fn dewPointDepressionCelsius(temperature_c: f64, dew_point_c: f64) f64 {
    return temperature_c - dew_point_c;
}

/// Relative humidity in percent estimated from temperature and dew point.
pub fn relativeHumidityFromDewPointPercent(temperature_c: f64, dew_point_c: f64) f64 {
    const saturation_at_dew_point = saturationVaporPressureHpa(dew_point_c);
    const saturation_at_temperature = saturationVaporPressureHpa(temperature_c);
    if (saturation_at_temperature <= 0.0) return 0.0;
    return 100.0 * saturation_at_dew_point / saturation_at_temperature;
}

/// Vapor pressure deficit in hectopascals.
pub fn vaporPressureDeficitHpa(temperature_c: f64, relative_humidity_percent: f64) f64 {
    const saturation = saturationVaporPressureHpa(temperature_c);
    const actual = vaporPressureFromRelativeHumidityHpa(temperature_c, relative_humidity_percent);
    const deficit = saturation - actual;
    if (deficit < 0.0) return 0.0;
    return deficit;
}

/// Virtual temperature in degrees Celsius from pressure, temperature, and relative humidity.
pub fn virtualTemperatureCelsius(pressure_hpa: f64, temperature_c: f64, relative_humidity_percent: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0 or pressure_hpa <= 0.0) return temperature_c;
    const vapor_pressure = vaporPressureFromRelativeHumidityHpa(temperature_c, relative_humidity_percent);
    const gas_constant_ratio: f64 = 287.058 / 461.495;
    const denominator = 1.0 - (1.0 - gas_constant_ratio) * vapor_pressure / pressure_hpa;
    if (denominator <= 0.0) return temperature_c;
    return temperature_k / denominator - 273.15;
}

/// Potential temperature in degrees Celsius from pressure and temperature.
pub fn potentialTemperatureCelsius(pressure_hpa: f64, temperature_c: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0 or pressure_hpa <= 0.0) return temperature_c;
    const exponent: f64 = 287.058 / 1004.685;
    return temperature_k * std.math.pow(f64, 1000.0 / pressure_hpa, exponent) - 273.15;
}

/// Virtual potential temperature in degrees Celsius from pressure, temperature, and relative humidity.
pub fn virtualPotentialTemperatureCelsius(pressure_hpa: f64, temperature_c: f64, relative_humidity_percent: f64) f64 {
    return potentialTemperatureCelsius(pressure_hpa, virtualTemperatureCelsius(pressure_hpa, temperature_c, relative_humidity_percent));
}

/// Saturation mixing ratio in grams per kilogram from pressure and temperature.
pub fn saturationMixingRatioGramsPerKilogram(pressure_hpa: f64, temperature_c: f64) f64 {
    return mixingRatioGramsPerKilogram(pressure_hpa, temperature_c, 100.0);
}

/// Specific humidity in grams per kilogram from pressure, temperature, and relative humidity.
pub fn specificHumidityGramsPerKilogram(pressure_hpa: f64, temperature_c: f64, relative_humidity_percent: f64) f64 {
    const vapor_pressure = vaporPressureFromRelativeHumidityHpa(temperature_c, relative_humidity_percent);
    if (pressure_hpa <= 0.0) return 0.0;
    const denominator = pressure_hpa - (1.0 - 0.621945) * vapor_pressure;
    if (denominator <= 0.0) return 0.0;
    return 1000.0 * 0.621945 * vapor_pressure / denominator;
}

/// Dry adiabatic lapse rate in degrees Celsius per kilometer.
pub fn dryAdiabaticLapseRateCelsiusPerKilometer() f64 {
    const gravity: f64 = 9.80665;
    const specific_heat_dry_air: f64 = 1004.685;
    return gravity / specific_heat_dry_air * 1000.0;
}

/// Saturated moist adiabatic lapse rate in degrees Celsius per kilometer.
pub fn moistAdiabaticLapseRateCelsiusPerKilometer(temperature_c: f64, pressure_hpa: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0 or pressure_hpa <= 0.0) return 0.0;

    const saturation_mixing_ratio = saturationMixingRatioGramsPerKilogram(pressure_hpa, temperature_c) / 1000.0;
    const latent_heat_vaporization: f64 = 2501000.0;
    const gas_constant_dry_air: f64 = 287.058;
    const gas_constant_water_vapor: f64 = 461.495;
    const specific_heat_dry_air: f64 = 1004.685;
    const gravity: f64 = 9.80665;

    const numerator = gravity / specific_heat_dry_air *
        (1.0 + latent_heat_vaporization * saturation_mixing_ratio / (gas_constant_dry_air * temperature_k));
    const denominator = 1.0 +
        (latent_heat_vaporization * latent_heat_vaporization * saturation_mixing_ratio) /
        (specific_heat_dry_air * gas_constant_water_vapor * temperature_k * temperature_k);
    if (denominator <= 0.0) return 0.0;
    return numerator / denominator * 1000.0;
}

/// Equivalent potential temperature in degrees Celsius.
pub fn equivalentPotentialTemperatureCelsius(pressure_hpa: f64, temperature_c: f64, relative_humidity_percent: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0 or pressure_hpa <= 0.0) return temperature_c;

    const dew_point = dewPointFromRelativeHumidityCelsius(temperature_c, relative_humidity_percent);
    const lifting_condensation_temperature_c = temperature_c - 1.22 * (temperature_c - dew_point);
    const lifting_condensation_temperature_k = lifting_condensation_temperature_c + 273.15;
    if (lifting_condensation_temperature_k <= 0.0) return temperature_c;

    const mixing_ratio_kgkg = mixingRatioGramsPerKilogram(pressure_hpa, temperature_c, relative_humidity_percent) / 1000.0;
    const potential_temperature_k = potentialTemperatureCelsius(pressure_hpa, temperature_c) + 273.15;
    const exponent = (3.376 / lifting_condensation_temperature_k - 0.00254) *
        (mixing_ratio_kgkg * 1000.0) *
        (1.0 + 0.81 * mixing_ratio_kgkg);
    return potential_temperature_k * std.math.exp(exponent) - 273.15;
}

/// Wet-bulb potential temperature in degrees Celsius.
pub fn wetBulbPotentialTemperatureCelsius(pressure_hpa: f64, temperature_c: f64, relative_humidity_percent: f64) f64 {
    const wet_bulb = wetBulbTemperatureCelsius(temperature_c, relative_humidity_percent);
    return potentialTemperatureCelsius(pressure_hpa, wet_bulb);
}

/// Density potential temperature in degrees Celsius.
pub fn densityPotentialTemperatureCelsius(pressure_hpa: f64, temperature_c: f64, relative_humidity_percent: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0 or pressure_hpa <= 0.0) return temperature_c;

    const mixing_ratio_kgkg = mixingRatioGramsPerKilogram(pressure_hpa, temperature_c, relative_humidity_percent) / 1000.0;
    const potential_temperature_k = potentialTemperatureCelsius(pressure_hpa, temperature_c) + 273.15;
    const denominator = 1.0 + mixing_ratio_kgkg;
    if (denominator <= 0.0) return temperature_c;
    const factor = (1.0 + mixing_ratio_kgkg / 0.621945) / denominator;
    return potential_temperature_k * factor - 273.15;
}

/// Approximate lifting condensation level temperature in degrees Celsius.
pub fn liftingCondensationLevelTemperatureCelsius(temperature_c: f64, dew_point_c: f64) f64 {
    const difference = temperature_c - dew_point_c;
    if (difference < 0.0) return temperature_c;
    return temperature_c - 1.22 * difference;
}

/// Approximate lifting condensation level pressure in hectopascals.
pub fn liftingCondensationLevelPressureHpa(pressure_hpa: f64, temperature_c: f64, dew_point_c: f64) f64 {
    const temperature_k = temperature_c + 273.15;
    if (temperature_k <= 0.0 or pressure_hpa <= 0.0) return pressure_hpa;

    const lifting_temperature_k = liftingCondensationLevelTemperatureCelsius(temperature_c, dew_point_c) + 273.15;
    if (lifting_temperature_k <= 0.0 or lifting_temperature_k > temperature_k) return pressure_hpa;
    const exponent: f64 = 1004.685 / 287.058;
    return pressure_hpa * std.math.pow(f64, lifting_temperature_k / temperature_k, exponent);
}

/// Estimate a parcel's temperature in degrees Celsius after it is lifted to another
/// pressure level. Dry adiabatic ascent is used below the lifting condensation
/// level and a pseudoadiabatic, equivalent-potential-temperature-conserving ascent
/// is used above it.
pub fn parcelTemperatureAtPressure(start_pressure_hpa: f64, start_temperature_c: f64, start_dew_point_c: f64, target_pressure_hpa: f64) f64 {
    if (start_pressure_hpa <= 0.0 or target_pressure_hpa <= 0.0) return start_temperature_c;

    const lcl_pressure = liftingCondensationLevelPressureHpa(start_pressure_hpa, start_temperature_c, start_dew_point_c);
    const lcl_temperature = liftingCondensationLevelTemperatureCelsius(start_temperature_c, start_dew_point_c);

    if (target_pressure_hpa >= lcl_pressure) {
        const exponent: f64 = 287.058 / 1004.685;
        return (start_temperature_c + 273.15) * std.math.pow(f64, target_pressure_hpa / start_pressure_hpa, exponent) - 273.15;
    }

    const theta_e = equivalentPotentialTemperatureCelsius(lcl_pressure, lcl_temperature, 100.0);

    var low: f64 = -120.0;
    var high: f64 = 120.0;
    while (equivalentPotentialTemperatureCelsius(target_pressure_hpa, high, 100.0) < theta_e and high < 200.0) {
        high += 20.0;
    }
    while (equivalentPotentialTemperatureCelsius(target_pressure_hpa, low, 100.0) > theta_e and low > -200.0) {
        low -= 20.0;
    }

    var iteration: usize = 0;
    while (iteration < 100) : (iteration += 1) {
        const mid = (low + high) / 2.0;
        const value = equivalentPotentialTemperatureCelsius(target_pressure_hpa, mid, 100.0);
        if (value > theta_e) {
            high = mid;
        } else {
            low = mid;
        }
    }
    return (low + high) / 2.0;
}

/// Showalter index. A parcel is lifted from 850 hPa to 500 hPa.
pub fn showalterIndex(temperature_850_c: f64, dew_point_850_c: f64, temperature_500_c: f64) f64 {
    const parcel_temperature_500 = parcelTemperatureAtPressure(850.0, temperature_850_c, dew_point_850_c, 500.0);
    return temperature_500_c - parcel_temperature_500;
}

/// Lifted index for a surface parcel and the 500 hPa environment temperature.
pub fn liftedIndex(surface_pressure_hpa: f64, surface_temperature_c: f64, surface_dew_point_c: f64, temperature_500_c: f64) f64 {
    const parcel_temperature_500 = parcelTemperatureAtPressure(surface_pressure_hpa, surface_temperature_c, surface_dew_point_c, 500.0);
    return temperature_500_c - parcel_temperature_500;
}

/// K index from temperatures and dew points at 850, 700, and 500 hPa.
pub fn kIndex(temperature_850_c: f64, dew_point_850_c: f64, temperature_700_c: f64, dew_point_700_c: f64, temperature_500_c: f64) f64 {
    return (temperature_850_c - temperature_500_c) + dew_point_850_c - (temperature_700_c - dew_point_700_c);
}

/// Vertical totals index.
pub fn verticalTotalsIndex(temperature_850_c: f64, temperature_500_c: f64) f64 {
    return temperature_850_c - temperature_500_c;
}

/// Cross totals index.
pub fn crossTotalsIndex(dew_point_850_c: f64, temperature_500_c: f64) f64 {
    return dew_point_850_c - temperature_500_c;
}

/// Total totals index.
pub fn totalTotalsIndex(temperature_850_c: f64, dew_point_850_c: f64, temperature_500_c: f64) f64 {
    return temperature_850_c + dew_point_850_c - 2.0 * temperature_500_c;
}

/// Cloud base height in meters from temperature and dew point.
pub fn cloudBaseHeightMeters(temperature_c: f64, dew_point_c: f64) f64 {
    return liftingCondensationLevelMeters(temperature_c, dew_point_c);
}

/// Cloud base height in feet from temperature and dew point.
pub fn cloudBaseHeightFeet(temperature_c: f64, dew_point_c: f64) f64 {
    return cloudBaseHeightMeters(temperature_c, dew_point_c) * 3.280839895;
}

/// Dry Brunt-Vaisala frequency squared in inverse seconds squared.
pub fn dryBruntVaisalaFrequencySquared(temperature_k: f64, environmental_lapse_rate_c_per_km: f64) f64 {
    if (temperature_k <= 0.0) return 0.0;
    const dry_rate = dryAdiabaticLapseRateCelsiusPerKilometer();
    return 9.80665 / temperature_k * (dry_rate - environmental_lapse_rate_c_per_km) / 1000.0;
}

/// Estimate freezing level height in meters from a surface temperature and lapse rate.
pub fn freezingLevelHeightMeters(surface_temperature_c: f64, lapse_rate_c_per_km: f64) f64 {
    if (surface_temperature_c <= 0.0 or lapse_rate_c_per_km <= 0.0) return 0.0;
    return surface_temperature_c / lapse_rate_c_per_km * 1000.0;
}

/// Convective available potential energy in joules per kilogram for a sounding.
pub fn convectiveAvailablePotentialEnergyJoulesPerKilogram(
    pressures_hpa: []const f64,
    temperatures_c: []const f64,
    dew_points_c: []const f64,
    parcel_pressure_hpa: f64,
    parcel_temperature_c: f64,
    parcel_dew_point_c: f64,
) f64 {
    if (pressures_hpa.len < 2 or pressures_hpa.len != temperatures_c.len or pressures_hpa.len != dew_points_c.len) return 0.0;

    const parcel_lcl_pressure = liftingCondensationLevelPressureHpa(parcel_pressure_hpa, parcel_temperature_c, parcel_dew_point_c);
    const parcel_relative_humidity = relativeHumidityFromDewPointPercent(parcel_temperature_c, parcel_dew_point_c);
    const parcel_mixing_ratio_gkg = mixingRatioGramsPerKilogram(parcel_pressure_hpa, parcel_temperature_c, parcel_relative_humidity);

    var cape: f64 = 0.0;
    var i: usize = 0;
    while (i + 1 < pressures_hpa.len) : (i += 1) {
        const p1 = pressures_hpa[i];
        const p2 = pressures_hpa[i + 1];
        if (p1 <= 0.0 or p2 <= 0.0 or p1 <= p2) continue;

        const env_t1 = temperatures_c[i];
        const env_t2 = temperatures_c[i + 1];
        const env_td1 = dew_points_c[i];
        const env_td2 = dew_points_c[i + 1];

        const env_rh1 = relativeHumidityFromDewPointPercent(env_t1, env_td1);
        const env_rh2 = relativeHumidityFromDewPointPercent(env_t2, env_td2);
        const env_tv1 = virtualTemperatureCelsius(p1, env_t1, env_rh1) + 273.15;
        const env_tv2 = virtualTemperatureCelsius(p2, env_t2, env_rh2) + 273.15;

        const parcel_t1 = parcelTemperatureAtPressure(parcel_pressure_hpa, parcel_temperature_c, parcel_dew_point_c, p1);
        const parcel_t2 = parcelTemperatureAtPressure(parcel_pressure_hpa, parcel_temperature_c, parcel_dew_point_c, p2);

        const parcel_rh1 = if (p1 >= parcel_lcl_pressure) blk: {
            const mixing_ratio_kgkg = parcel_mixing_ratio_gkg / 1000.0;
            const vapor_pressure = p1 * mixing_ratio_kgkg / (0.621945 + mixing_ratio_kgkg);
            const saturation = saturationVaporPressureHpa(parcel_t1);
            break :blk if (saturation <= 0.0) 0.0 else 100.0 * vapor_pressure / saturation;
        } else 100.0;
        const parcel_rh2 = if (p2 >= parcel_lcl_pressure) blk: {
            const mixing_ratio_kgkg = parcel_mixing_ratio_gkg / 1000.0;
            const vapor_pressure = p2 * mixing_ratio_kgkg / (0.621945 + mixing_ratio_kgkg);
            const saturation = saturationVaporPressureHpa(parcel_t2);
            break :blk if (saturation <= 0.0) 0.0 else 100.0 * vapor_pressure / saturation;
        } else 100.0;

        const parcel_tv1 = virtualTemperatureCelsius(p1, parcel_t1, parcel_rh1) + 273.15;
        const parcel_tv2 = virtualTemperatureCelsius(p2, parcel_t2, parcel_rh2) + 273.15;

        const thickness = hypsometricHeightMeters(p1, p2, (env_t1 + env_t2) / 2.0);
        if (thickness <= 0.0) continue;

        const buoyancy1 = 9.80665 * (parcel_tv1 - env_tv1) / env_tv1;
        const buoyancy2 = 9.80665 * (parcel_tv2 - env_tv2) / env_tv2;
        const layer_value = (buoyancy1 + buoyancy2) / 2.0 * thickness;
        if (layer_value > 0.0) cape += layer_value;
    }
    return cape;
}

/// Convective inhibition in joules per kilogram for a sounding.
pub fn convectiveInhibitionJoulesPerKilogram(
    pressures_hpa: []const f64,
    temperatures_c: []const f64,
    dew_points_c: []const f64,
    parcel_pressure_hpa: f64,
    parcel_temperature_c: f64,
    parcel_dew_point_c: f64,
) f64 {
    if (pressures_hpa.len < 2 or pressures_hpa.len != temperatures_c.len or pressures_hpa.len != dew_points_c.len) return 0.0;

    const parcel_lcl_pressure = liftingCondensationLevelPressureHpa(parcel_pressure_hpa, parcel_temperature_c, parcel_dew_point_c);
    const parcel_relative_humidity = relativeHumidityFromDewPointPercent(parcel_temperature_c, parcel_dew_point_c);
    const parcel_mixing_ratio_gkg = mixingRatioGramsPerKilogram(parcel_pressure_hpa, parcel_temperature_c, parcel_relative_humidity);

    var cin: f64 = 0.0;
    var i: usize = 0;
    while (i + 1 < pressures_hpa.len) : (i += 1) {
        const p1 = pressures_hpa[i];
        const p2 = pressures_hpa[i + 1];
        if (p1 <= 0.0 or p2 <= 0.0 or p1 <= p2) continue;

        const env_t1 = temperatures_c[i];
        const env_t2 = temperatures_c[i + 1];
        const env_td1 = dew_points_c[i];
        const env_td2 = dew_points_c[i + 1];

        const env_rh1 = relativeHumidityFromDewPointPercent(env_t1, env_td1);
        const env_rh2 = relativeHumidityFromDewPointPercent(env_t2, env_td2);
        const env_tv1 = virtualTemperatureCelsius(p1, env_t1, env_rh1) + 273.15;
        const env_tv2 = virtualTemperatureCelsius(p2, env_t2, env_rh2) + 273.15;

        const parcel_t1 = parcelTemperatureAtPressure(parcel_pressure_hpa, parcel_temperature_c, parcel_dew_point_c, p1);
        const parcel_t2 = parcelTemperatureAtPressure(parcel_pressure_hpa, parcel_temperature_c, parcel_dew_point_c, p2);

        const parcel_rh1 = if (p1 >= parcel_lcl_pressure) blk: {
            const mixing_ratio_kgkg = parcel_mixing_ratio_gkg / 1000.0;
            const vapor_pressure = p1 * mixing_ratio_kgkg / (0.621945 + mixing_ratio_kgkg);
            const saturation = saturationVaporPressureHpa(parcel_t1);
            break :blk if (saturation <= 0.0) 0.0 else 100.0 * vapor_pressure / saturation;
        } else 100.0;
        const parcel_rh2 = if (p2 >= parcel_lcl_pressure) blk: {
            const mixing_ratio_kgkg = parcel_mixing_ratio_gkg / 1000.0;
            const vapor_pressure = p2 * mixing_ratio_kgkg / (0.621945 + mixing_ratio_kgkg);
            const saturation = saturationVaporPressureHpa(parcel_t2);
            break :blk if (saturation <= 0.0) 0.0 else 100.0 * vapor_pressure / saturation;
        } else 100.0;

        const parcel_tv1 = virtualTemperatureCelsius(p1, parcel_t1, parcel_rh1) + 273.15;
        const parcel_tv2 = virtualTemperatureCelsius(p2, parcel_t2, parcel_rh2) + 273.15;

        const thickness = hypsometricHeightMeters(p1, p2, (env_t1 + env_t2) / 2.0);
        if (thickness <= 0.0) continue;

        const buoyancy1 = 9.80665 * (parcel_tv1 - env_tv1) / env_tv1;
        const buoyancy2 = 9.80665 * (parcel_tv2 - env_tv2) / env_tv2;
        const layer_value = (buoyancy1 + buoyancy2) / 2.0 * thickness;
        if (layer_value < 0.0) cin += layer_value;
    }
    return cin;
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
    try std.testing.expectApproxEqAbs(hpa, inchesOfWaterToHectopascals(hectopascalsToInchesOfWater(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, millimetersOfWaterToHectopascals(hectopascalsToMillimetersOfWater(hpa)), 1e-9);
    try std.testing.expectApproxEqAbs(hpa, centimetersOfWaterToHectopascals(hectopascalsToCentimetersOfWater(hpa)), 1e-9);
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

test "metric altitude helpers scale feet helpers" {
    try std.testing.expectApproxEqAbs(pressureAltitudeFeet(850.0) * 0.3048, pressureAltitudeMeters(850.0), 1e-9);
    try std.testing.expectApproxEqAbs(densityAltitudeFeet(850.0, 20.0) * 0.3048, densityAltitudeMeters(850.0, 20.0), 1e-9);
}

test "standard atmosphere values at sea level" {
    try std.testing.expectApproxEqAbs(@as(f64, 15.0), standardTemperatureCelsiusAtAltitude(0.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 288.15), standardTemperatureKelvinAtAltitude(0.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 1.225), standardAirDensityAtAltitude(0.0), 1e-3);
}

test "air density increases with pressure" {
    try std.testing.expect(airDensity(1013.25, 15.0) > airDensity(850.0, 15.0));
}

test "scale height is positive at standard temperature" {
    const scale_height = scaleHeightMeters(15.0);
    try std.testing.expect(scale_height > 8000.0);
    try std.testing.expect(scale_height < 9000.0);
}

test "hypsometric height between 1000 and 500 hPa" {
    const height = hypsometricHeightMeters(1000.0, 500.0, 0.0);
    try std.testing.expect(height > 5500.0);
    try std.testing.expect(height < 5600.0);
}

test "saturation vapor pressure at zero celsius" {
    try std.testing.expectApproxEqAbs(@as(f64, 6.1078), saturationVaporPressureHpa(0.0), 1e-4);
}

test "dew point recovers temperature at saturation" {
    try std.testing.expectApproxEqAbs(@as(f64, 20.0), dewPointFromRelativeHumidityCelsius(20.0, 100.0), 1e-6);
}

test "relative humidity round trips through vapor pressure" {
    const rh = 45.0;
    const vapor_pressure = vaporPressureFromRelativeHumidityHpa(25.0, rh);
    try std.testing.expectApproxEqAbs(rh, relativeHumidityFromVaporPressurePercent(25.0, vapor_pressure), 1e-9);
}

test "mixing ratio is positive" {
    try std.testing.expect(mixingRatioGramsPerKilogram(1013.25, 25.0, 50.0) > 0.0);
}

test "lifting condensation level is zero at saturation" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), liftingCondensationLevelMeters(20.0, 20.0), 1e-9);
}

test "wet bulb is between dew point and temperature" {
    const dew_point = dewPointFromRelativeHumidityCelsius(30.0, 50.0);
    const wet_bulb = wetBulbTemperatureCelsius(30.0, 50.0);
    try std.testing.expect(wet_bulb > dew_point);
    try std.testing.expect(wet_bulb < 30.0);
}

test "dew point depression is zero at saturation" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), dewPointDepressionCelsius(20.0, 20.0), 1e-9);
}

test "relative humidity from dew point round trips" {
    const rh = 45.0;
    const dew_point = dewPointFromRelativeHumidityCelsius(25.0, rh);
    try std.testing.expectApproxEqAbs(rh, relativeHumidityFromDewPointPercent(25.0, dew_point), 1e-6);
}

test "vapor pressure deficit is zero at saturation" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), vaporPressureDeficitHpa(25.0, 100.0), 1e-9);
}

test "virtual temperature exceeds air temperature at high humidity" {
    const virtual_temperature = virtualTemperatureCelsius(1013.25, 25.0, 50.0);
    try std.testing.expect(virtual_temperature > 25.0);
    try std.testing.expect(virtual_temperature < 28.0);
}

test "potential temperature equals temperature at 1000 hPa" {
    try std.testing.expectApproxEqAbs(@as(f64, 25.0), potentialTemperatureCelsius(1000.0, 25.0), 1e-9);
}

test "potential temperature increases below 1000 hPa" {
    try std.testing.expect(potentialTemperatureCelsius(850.0, 25.0) > 25.0);
}

test "virtual potential temperature exceeds potential temperature at high humidity" {
    const potential_temperature = potentialTemperatureCelsius(1013.25, 25.0);
    const virtual_potential_temperature = virtualPotentialTemperatureCelsius(1013.25, 25.0, 50.0);
    try std.testing.expect(virtual_potential_temperature > potential_temperature);
}

test "saturation mixing ratio exceeds humid mixing ratio" {
    const saturation_mixing_ratio = saturationMixingRatioGramsPerKilogram(1013.25, 25.0);
    const humid_mixing_ratio = mixingRatioGramsPerKilogram(1013.25, 25.0, 50.0);
    try std.testing.expect(saturation_mixing_ratio > humid_mixing_ratio);
}

test "specific humidity is less than mixing ratio" {
    const specific_humidity = specificHumidityGramsPerKilogram(1013.25, 25.0, 50.0);
    const mixing_ratio = mixingRatioGramsPerKilogram(1013.25, 25.0, 50.0);
    try std.testing.expect(specific_humidity > 0.0);
    try std.testing.expect(specific_humidity < mixing_ratio);
}

test "dry adiabatic lapse rate is standard" {
    try std.testing.expectApproxEqAbs(@as(f64, 9.76), dryAdiabaticLapseRateCelsiusPerKilometer(), 0.02);
}

test "moist adiabatic lapse rate is positive and below dry rate" {
    const dry_rate = dryAdiabaticLapseRateCelsiusPerKilometer();
    const moist_rate = moistAdiabaticLapseRateCelsiusPerKilometer(20.0, 1013.25);
    try std.testing.expect(moist_rate > 0.0);
    try std.testing.expect(moist_rate < dry_rate);
}

test "equivalent potential temperature exceeds potential temperature" {
    const potential_temperature = potentialTemperatureCelsius(1000.0, 20.0);
    const equivalent_potential_temperature = equivalentPotentialTemperatureCelsius(1000.0, 20.0, 50.0);
    try std.testing.expect(equivalent_potential_temperature > potential_temperature);
}

test "wet-bulb potential temperature is between dew point and air temperature" {
    const dew_point = dewPointFromRelativeHumidityCelsius(20.0, 50.0);
    const wet_bulb_potential = wetBulbPotentialTemperatureCelsius(1013.25, 20.0, 50.0);
    try std.testing.expect(wet_bulb_potential > dew_point);
    try std.testing.expect(wet_bulb_potential < 20.0);
}

test "density potential temperature exceeds potential temperature at high humidity" {
    const potential_temperature = potentialTemperatureCelsius(1013.25, 25.0);
    const density_potential_temperature = densityPotentialTemperatureCelsius(1013.25, 25.0, 50.0);
    try std.testing.expect(density_potential_temperature > potential_temperature);
}

test "lifting condensation level temperature is below air temperature" {
    const dew_point = dewPointFromRelativeHumidityCelsius(20.0, 50.0);
    const lifting_temperature = liftingCondensationLevelTemperatureCelsius(20.0, dew_point);
    try std.testing.expect(lifting_temperature < 20.0);
    try std.testing.expect(lifting_temperature > dew_point);
}

test "lifting condensation level pressure is below station pressure" {
    const dew_point = dewPointFromRelativeHumidityCelsius(20.0, 50.0);
    const lifting_pressure = liftingCondensationLevelPressureHpa(1013.25, 20.0, dew_point);
    try std.testing.expect(lifting_pressure > 0.0);
    try std.testing.expect(lifting_pressure < 1013.25);
}

test "parcel temperature is unchanged at its starting pressure" {
    try std.testing.expectApproxEqAbs(@as(f64, 20.0), parcelTemperatureAtPressure(850.0, 20.0, 10.0, 850.0), 1e-9);
}

test "parcel temperature decreases when lifted" {
    const lifted = parcelTemperatureAtPressure(850.0, 20.0, 10.0, 500.0);
    try std.testing.expect(lifted < 20.0);
    try std.testing.expect(lifted > -80.0);
}

test "showalter index is finite" {
    const index = showalterIndex(20.0, 10.0, -10.0);
    try std.testing.expect(std.math.isFinite(index));
}

test "lifted index is finite" {
    const index = liftedIndex(1000.0, 25.0, 15.0, -10.0);
    try std.testing.expect(std.math.isFinite(index));
}

test "k index matches its definition" {
    try std.testing.expectApproxEqAbs(@as(f64, 30.0), kIndex(20.0, 14.0, 10.0, 4.0, -5.0), 1e-12);
}

test "total totals index matches its definition" {
    try std.testing.expectApproxEqAbs(@as(f64, 49.0), totalTotalsIndex(20.0, 14.0, -7.5), 1e-12);
}

test "cloud base height scales with temperature dew point spread" {
    try std.testing.expectApproxEqAbs(@as(f64, 1250.0), cloudBaseHeightMeters(20.0, 10.0), 1e-9);
    try std.testing.expect(cloudBaseHeightFeet(20.0, 10.0) > 4000.0);
}

test "dry brunt-vaisala frequency is positive for stable air" {
    try std.testing.expect(dryBruntVaisalaFrequencySquared(288.15, 5.0) > 0.0);
    try std.testing.expect(dryBruntVaisalaFrequencySquared(288.15, 12.0) < 0.0);
}

test "freezing level height is positive" {
    try std.testing.expectApproxEqAbs(@as(f64, 2000.0), freezingLevelHeightMeters(20.0, 10.0), 1e-9);
}

test "cape and cin are finite for a sample sounding" {
    const pressures = [_]f64{ 1000.0, 925.0, 850.0, 700.0, 500.0, 300.0 };
    const temperatures = [_]f64{ 28.0, 24.0, 18.0, 10.0, 0.0, -20.0 };
    const dew_points = [_]f64{ 22.0, 19.0, 14.0, 6.0, -5.0, -30.0 };
    const cape = convectiveAvailablePotentialEnergyJoulesPerKilogram(&pressures, &temperatures, &dew_points, 1000.0, 30.0, 24.0);
    const cin = convectiveInhibitionJoulesPerKilogram(&pressures, &temperatures, &dew_points, 1000.0, 30.0, 24.0);
    try std.testing.expect(std.math.isFinite(cape));
    try std.testing.expect(std.math.isFinite(cin));
    try std.testing.expect(cape >= 0.0);
    try std.testing.expect(cin <= 0.0);
}
