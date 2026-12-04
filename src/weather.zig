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

/// Return true when the code represents drizzle.
pub fn isDrizzleCode(code: i64) bool {
    return switch (code) {
        51, 53, 55, 56, 57 => true,
        else => false,
    };
}

/// Return true when the code represents rain.
pub fn isRainCode(code: i64) bool {
    return switch (code) {
        61, 63, 65, 66, 67, 80, 81, 82 => true,
        else => false,
    };
}

/// Return true when the code represents snow.
pub fn isSnowCode(code: i64) bool {
    return switch (code) {
        71, 73, 75, 77, 85, 86 => true,
        else => false,
    };
}

/// Return true when the code represents fog.
pub fn isFogCode(code: i64) bool {
    return code == 45 or code == 48;
}

/// Return the 16-point compass direction for an angle in degrees.
pub fn cardinalDirection(degrees: f64) []const u8 {
    const directions = [_][]const u8{
        "N",   "NNE", "NE",  "ENE", "E",   "ESE", "SE",  "SSE",
        "S",   "SSW", "SW",  "WSW", "W",   "WNW", "NW",  "NNW",
    };
    var normalized = degrees;
    while (normalized < 0.0) normalized += 360.0;
    while (normalized >= 360.0) normalized -= 360.0;
    const index = @as(usize, @intFromFloat(@floor((normalized + 11.25) / 22.5))) % 16;
    return directions[index];
}

/// Return the Beaufort force for a wind speed in kilometers per hour.
pub fn beaufortScale(wind_kmh: f64) u8 {
    if (wind_kmh < 1.0) return 0;
    if (wind_kmh < 6.0) return 1;
    if (wind_kmh < 12.0) return 2;
    if (wind_kmh < 20.0) return 3;
    if (wind_kmh < 29.0) return 4;
    if (wind_kmh < 39.0) return 5;
    if (wind_kmh < 50.0) return 6;
    if (wind_kmh < 62.0) return 7;
    if (wind_kmh < 75.0) return 8;
    if (wind_kmh < 89.0) return 9;
    if (wind_kmh < 103.0) return 10;
    if (wind_kmh < 118.0) return 11;
    return 12;
}

/// Return a human-readable description for a Beaufort force.
pub fn beaufortDescription(force: u8) []const u8 {
    return switch (force) {
        0 => "Calm",
        1 => "Light air",
        2 => "Light breeze",
        3 => "Gentle breeze",
        4 => "Moderate breeze",
        5 => "Fresh breeze",
        6 => "Strong breeze",
        7 => "Near gale",
        8 => "Gale",
        9 => "Strong gale",
        10 => "Storm",
        11 => "Violent storm",
        12 => "Hurricane",
        else => "Unknown",
    };
}

/// Estimate wind chill in Celsius using the standard formula.
pub fn windChillCelsius(temp_c: f64, wind_kmh: f64) f64 {
    if (temp_c > 10.0 or wind_kmh < 4.8) return temp_c;
    const wind_term = std.math.pow(f64, wind_kmh, 0.16);
    return 13.12 + 0.6215 * temp_c - 11.37 * wind_term + 0.3965 * temp_c * wind_term;
}

/// Estimate the heat index in Celsius using the Rothfusz regression.
pub fn heatIndexCelsius(temp_c: f64, humidity: f64) f64 {
    if (temp_c < 26.6667 or humidity < 40.0) return temp_c;
    const t = celsiusToFahrenheit(temp_c);
    const rh = if (humidity > 100.0) 100.0 else humidity;
    const hi = -42.379 +
        2.04901523 * t +
        10.14333127 * rh -
        0.22475541 * t * rh -
        0.00683783 * t * t -
        0.05481717 * rh * rh +
        0.00122874 * t * t * rh +
        0.00085282 * t * rh * rh -
        0.00000199 * t * t * rh * rh;
    return fahrenheitToCelsius(hi);
}

/// Estimate the dew point in Celsius from temperature and relative humidity.
pub fn dewPointCelsius(temp_c: f64, humidity: f64) f64 {
    if (humidity <= 0.0) return temp_c;
    const rh = if (humidity > 100.0) 100.0 else humidity;
    const a = 17.27;
    const b = 237.7;
    const alpha = (a * temp_c) / (b + temp_c) + std.math.ln(rh / 100.0);
    return (b * alpha) / (a - alpha);
}

/// Describe relative humidity in broad comfort terms.
pub fn humidityComfort(humidity: f64) []const u8 {
    if (humidity < 30.0) return "Dry";
    if (humidity < 60.0) return "Comfortable";
    if (humidity < 80.0) return "Humid";
    return "Very humid";
}

/// Classify a UV index value.
pub fn uvIndexCategory(uv: f64) []const u8 {
    if (uv < 3.0) return "Low";
    if (uv < 6.0) return "Moderate";
    if (uv < 8.0) return "High";
    if (uv < 11.0) return "Very high";
    return "Extreme";
}

/// Describe cloud cover as a percentage.
pub fn cloudCoverDescription(cover: f64) []const u8 {
    if (cover <= 10.0) return "Clear";
    if (cover <= 25.0) return "Mostly clear";
    if (cover <= 50.0) return "Partly cloudy";
    if (cover <= 89.0) return "Mostly cloudy";
    return "Overcast";
}

/// Convert an atmospheric pressure from hectopascals to inches of mercury.
pub fn hPaToInHg(hpa: f64) f64 {
    return hpa * 0.029529983071445;
}

/// Convert an atmospheric pressure from inches of mercury to hectopascals.
pub fn inHgToHpa(inhg: f64) f64 {
    return inhg / 0.029529983071445;
}

/// Convert an atmospheric pressure from hectopascals to millimeters of mercury.
pub fn hPaToMmHg(hpa: f64) f64 {
    return hpa * 0.75006157584566;
}

/// Convert an atmospheric pressure from millimeters of mercury to hectopascals.
pub fn mmHgToHpa(mmHg: f64) f64 {
    return mmHg / 0.75006157584566;
}

/// Convert an atmospheric pressure from hectopascals to atmospheres.
pub fn hPaToAtm(hpa: f64) f64 {
    return hpa / 1013.25;
}

/// Convert an atmospheric pressure from atmospheres to hectopascals.
pub fn atmToHpa(atm: f64) f64 {
    return atm * 1013.25;
}

/// Convert an atmospheric pressure from hectopascals to pounds per square inch.
pub fn hPaToPsi(hpa: f64) f64 {
    return hpa * 0.014503773773;
}

/// Convert an atmospheric pressure from pounds per square inch to hectopascals.
pub fn psiToHpa(psi: f64) f64 {
    return psi / 0.014503773773;
}

/// Convert a visibility distance from meters to kilometers.
pub fn metersToKilometers(meters: f64) f64 {
    return meters / 1000.0;
}

/// Convert a visibility distance from kilometers to miles.
pub fn kilometersToMiles(km: f64) f64 {
    return km * 0.621371192237334;
}

/// Convert a visibility distance from meters to miles.
pub fn metersToMiles(meters: f64) f64 {
    return meters * 0.000621371192237334;
}

/// Describe a visibility distance in kilometers.
pub fn visibilityDescription(km: f64) []const u8 {
    if (km >= 10.0) return "Excellent";
    if (km >= 5.0) return "Good";
    if (km >= 2.0) return "Moderate";
    if (km >= 1.0) return "Poor";
    return "Very poor";
}

/// Alias for visibilityDescription.
pub fn visibilityCategory(km: f64) []const u8 {
    return visibilityDescription(km);
}

/// Convert a precipitation amount from millimeters to inches.
pub fn mmToInches(mm: f64) f64 {
    return mm / 25.4;
}

/// Convert a precipitation amount from inches to millimeters.
pub fn inchesToMm(inches: f64) f64 {
    return inches * 25.4;
}

/// Classify a precipitation rate in millimeters per hour.
pub fn precipitationIntensity(mm_per_hour: f64) []const u8 {
    if (mm_per_hour < 0.1) return "None";
    if (mm_per_hour < 2.5) return "Light";
    if (mm_per_hour < 7.6) return "Moderate";
    if (mm_per_hour < 50.0) return "Heavy";
    return "Violent";
}

/// Alias for precipitationIntensity.
pub fn precipitationIntensityDescription(mm_per_hour: f64) []const u8 {
    return precipitationIntensity(mm_per_hour);
}

/// Estimate an apparent (feels-like) temperature in Celsius.
pub fn apparentTemperatureCelsius(temp_c: f64, wind_kmh: f64, humidity: f64) f64 {
    if (temp_c <= 10.0 and wind_kmh >= 4.8) return windChillCelsius(temp_c, wind_kmh);
    if (temp_c >= 26.6667 and humidity >= 40.0) return heatIndexCelsius(temp_c, humidity);
    return temp_c;
}

/// Alias for apparentTemperatureCelsius.
pub fn feelsLikeCelsius(temp_c: f64, wind_kmh: f64, humidity: f64) f64 {
    return apparentTemperatureCelsius(temp_c, wind_kmh, humidity);
}

/// Estimate the wet-bulb temperature in Celsius using the Stull approximation.
pub fn wetBulbCelsius(temp_c: f64, humidity: f64) f64 {
    var rh = humidity;
    if (rh > 100.0) rh = 100.0;
    if (rh < 0.0) rh = 0.0;
    const term1 = temp_c * std.math.atan(0.151977 * std.math.sqrt(rh + 8.313659));
    const term2 = std.math.atan(temp_c + rh);
    const term3 = std.math.atan(rh - 1.676331);
    const term4 = 0.00391838 * std.math.pow(f64, rh, 1.5) * std.math.atan(0.023101 * rh);
    return term1 + term2 - term3 + term4 - 4.686035;
}

/// Estimate absolute humidity in grams per cubic meter.
pub fn absoluteHumidityGPerM3(temp_c: f64, humidity: f64) f64 {
    var rh = humidity;
    if (rh > 100.0) rh = 100.0;
    if (rh < 0.0) rh = 0.0;
    const saturation_pressure = 6.112 * std.math.exp((17.67 * temp_c) / (temp_c + 243.5));
    const vapor_pressure = saturation_pressure * rh / 100.0;
    return 216.7 * vapor_pressure / (temp_c + 273.15);
}

/// Estimate saturation vapor pressure in kilopascals using the Tetens equation.
pub fn saturationVaporPressureKpa(temp_c: f64) f64 {
    return 0.61078 * std.math.exp((17.27 * temp_c) / (temp_c + 237.3));
}

/// Estimate actual vapor pressure in kilopascals from temperature and relative humidity.
pub fn vaporPressureKpa(temp_c: f64, humidity: f64) f64 {
    var rh = humidity;
    if (rh > 100.0) rh = 100.0;
    if (rh < 0.0) rh = 0.0;
    return saturationVaporPressureKpa(temp_c) * rh / 100.0;
}

/// Estimate vapor pressure deficit in kilopascals.
pub fn vaporPressureDeficitKpa(temp_c: f64, humidity: f64) f64 {
    return saturationVaporPressureKpa(temp_c) - vaporPressureKpa(temp_c, humidity);
}

/// Estimate relative humidity from temperature and dew point.
pub fn relativeHumidityFromDewPoint(temp_c: f64, dewpoint_c: f64) f64 {
    const saturation_at_temp = saturationVaporPressureKpa(temp_c);
    if (saturation_at_temp <= 0.0) return 0.0;
    const rh = 100.0 * saturationVaporPressureKpa(dewpoint_c) / saturation_at_temp;
    if (rh > 100.0) return 100.0;
    if (rh < 0.0) return 0.0;
    return rh;
}

/// Estimate mixing ratio in grams per kilogram.
pub fn mixingRatioGPerKg(temp_c: f64, humidity: f64, pressure_hpa: f64) f64 {
    const vapor_pressure = vaporPressureKpa(temp_c, humidity);
    const pressure_kpa = pressure_hpa / 10.0;
    if (pressure_kpa <= vapor_pressure) return 0.0;
    return 621.945 * vapor_pressure / (pressure_kpa - vapor_pressure);
}

/// Estimate specific humidity in grams per kilogram.
pub fn specificHumidityGPerKg(temp_c: f64, humidity: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioGPerKg(temp_c, humidity, pressure_hpa);
    return 1000.0 * mixing_ratio / (1000.0 + mixing_ratio);
}

/// Estimate lifting condensation level height in meters.
pub fn liftingCondensationLevelMeters(temp_c: f64, dewpoint_c: f64) f64 {
    const difference = temp_c - dewpoint_c;
    if (difference <= 0.0) return 0.0;
    return 125.0 * difference;
}

/// Alias for liftingCondensationLevelMeters.
pub fn cloudBaseHeightMeters(temp_c: f64, dewpoint_c: f64) f64 {
    return liftingCondensationLevelMeters(temp_c, dewpoint_c);
}

/// Estimate humidex in Celsius.
pub fn humidexCelsius(temp_c: f64, humidity: f64) f64 {
    var rh = humidity;
    if (rh > 100.0) rh = 100.0;
    if (rh < 0.0) rh = 0.0;
    const vapor_pressure_hpa = 6.112 * std.math.pow(f64, 10.0, (7.5 * temp_c) / (237.7 + temp_c)) * rh / 100.0;
    return temp_c + (5.0 / 9.0) * (vapor_pressure_hpa - 10.0);
}

/// Describe humidex in broad comfort terms.
pub fn humidexCategory(humidex: f64) []const u8 {
    if (humidex < 30.0) return "Comfortable";
    if (humidex < 40.0) return "Some discomfort";
    if (humidex < 45.0) return "Great discomfort";
    if (humidex < 54.0) return "Dangerous";
    return "Heat stroke imminent";
}

/// Estimate virtual temperature in Celsius from temperature, humidity, and pressure.
pub fn virtualTemperatureCelsius(temp_c: f64, humidity: f64, pressure_hpa: f64) f64 {
    const mixing_ratio = mixingRatioGPerKg(temp_c, humidity, pressure_hpa);
    const temp_k = celsiusToKelvin(temp_c);
    const virtual_temp_k = temp_k * (1.0 + 0.00061 * mixing_ratio);
    return kelvinToCelsius(virtual_temp_k);
}

/// Estimate air density in kilograms per cubic meter.
pub fn airDensityKgPerM3(temp_c: f64, humidity: f64, pressure_hpa: f64) f64 {
    const temp_k = celsiusToKelvin(virtualTemperatureCelsius(temp_c, humidity, pressure_hpa));
    const pressure_pa = pressure_hpa * 100.0;
    return pressure_pa / (287.058 * temp_k);
}

/// Estimate potential temperature in Celsius using a 1000 hPa reference pressure.
pub fn potentialTemperatureCelsius(temp_c: f64, pressure_hpa: f64) f64 {
    const temp_k = celsiusToKelvin(temp_c);
    const theta_k = temp_k * std.math.pow(f64, 1000.0 / pressure_hpa, 0.285714285714);
    return kelvinToCelsius(theta_k);
}

/// Return the difference between temperature and dew point in Celsius.
pub fn dewPointSpreadCelsius(temp_c: f64, dewpoint_c: f64) f64 {
    return temp_c - dewpoint_c;
}

/// Convert a cloud-base height from meters to feet.
pub fn cloudBaseHeightFeet(temp_c: f64, dewpoint_c: f64) f64 {
    return cloudBaseHeightMeters(temp_c, dewpoint_c) * 3.280839895013123;
}

/// Classify a heat index value into a broad risk category.
pub fn heatIndexCategory(heat_index_c: f64) []const u8 {
    if (heat_index_c < 26.6667) return "No heat stress";
    if (heat_index_c < 32.2222) return "Caution";
    if (heat_index_c < 39.4444) return "Extreme caution";
    if (heat_index_c < 51.1111) return "Danger";
    return "Extreme danger";
}

/// Classify a wind chill value into a broad risk category.
pub fn windChillRisk(wind_chill_c: f64) []const u8 {
    if (wind_chill_c >= 0.0) return "Low";
    if (wind_chill_c >= -10.0) return "Moderate";
    if (wind_chill_c >= -25.0) return "High";
    if (wind_chill_c >= -45.0) return "Very high";
    return "Extreme";
}

/// Estimate wind chill in Fahrenheit using the existing Celsius formula.
pub fn windChillFahrenheit(temp_f: f64, wind_mph: f64) f64 {
    return celsiusToFahrenheit(windChillCelsius(fahrenheitToCelsius(temp_f), mphToKmh(wind_mph)));
}

/// Estimate the heat index in Fahrenheit using the existing Celsius formula.
pub fn heatIndexFahrenheit(temp_f: f64, humidity: f64) f64 {
    return celsiusToFahrenheit(heatIndexCelsius(fahrenheitToCelsius(temp_f), humidity));
}

/// Estimate the dew point in Fahrenheit from temperature and relative humidity.
pub fn dewPointFahrenheit(temp_f: f64, humidity: f64) f64 {
    return celsiusToFahrenheit(dewPointCelsius(fahrenheitToCelsius(temp_f), humidity));
}

/// Estimate the wet-bulb temperature in Fahrenheit using the existing Celsius formula.
pub fn wetBulbFahrenheit(temp_f: f64, humidity: f64) f64 {
    return celsiusToFahrenheit(wetBulbCelsius(fahrenheitToCelsius(temp_f), humidity));
}

/// Estimate an apparent (feels-like) temperature in Fahrenheit.
pub fn apparentTemperatureFahrenheit(temp_f: f64, wind_mph: f64, humidity: f64) f64 {
    const temp_c = fahrenheitToCelsius(temp_f);
    const wind_kmh = mphToKmh(wind_mph);
    if (temp_c <= 10.0 and wind_kmh >= 4.8) return celsiusToFahrenheit(windChillCelsius(temp_c, wind_kmh));
    if (temp_c >= 26.6667 and humidity >= 40.0) return celsiusToFahrenheit(heatIndexCelsius(temp_c, humidity));
    return temp_f;
}

/// Alias for apparentTemperatureFahrenheit.
pub fn feelsLikeFahrenheit(temp_f: f64, wind_mph: f64, humidity: f64) f64 {
    return apparentTemperatureFahrenheit(temp_f, wind_mph, humidity);
}

/// Estimate humidex in Fahrenheit using the existing Celsius formula.
pub fn humidexFahrenheit(temp_f: f64, humidity: f64) f64 {
    return celsiusToFahrenheit(humidexCelsius(fahrenheitToCelsius(temp_f), humidity));
}

/// Estimate absolute humidity in grams per cubic meter from a Fahrenheit temperature.
pub fn absoluteHumidityGPerM3Fahrenheit(temp_f: f64, humidity: f64) f64 {
    return absoluteHumidityGPerM3(fahrenheitToCelsius(temp_f), humidity);
}

/// Estimate saturation vapor pressure in kilopascals from a Fahrenheit temperature.
pub fn saturationVaporPressureKpaFahrenheit(temp_f: f64) f64 {
    return saturationVaporPressureKpa(fahrenheitToCelsius(temp_f));
}

/// Estimate actual vapor pressure in kilopascals from a Fahrenheit temperature and relative humidity.
pub fn vaporPressureKpaFahrenheit(temp_f: f64, humidity: f64) f64 {
    return vaporPressureKpa(fahrenheitToCelsius(temp_f), humidity);
}

/// Estimate vapor pressure deficit in kilopascals from a Fahrenheit temperature and relative humidity.
pub fn vaporPressureDeficitKpaFahrenheit(temp_f: f64, humidity: f64) f64 {
    return vaporPressureDeficitKpa(fahrenheitToCelsius(temp_f), humidity);
}

/// Estimate relative humidity from Fahrenheit temperatures.
pub fn relativeHumidityFromDewPointFahrenheit(temp_f: f64, dewpoint_f: f64) f64 {
    return relativeHumidityFromDewPoint(fahrenheitToCelsius(temp_f), fahrenheitToCelsius(dewpoint_f));
}

/// Estimate mixing ratio in grams per kilogram from a Fahrenheit temperature.
pub fn mixingRatioGPerKgFahrenheit(temp_f: f64, humidity: f64, pressure_hpa: f64) f64 {
    return mixingRatioGPerKg(fahrenheitToCelsius(temp_f), humidity, pressure_hpa);
}

/// Estimate specific humidity in grams per kilogram from a Fahrenheit temperature.
pub fn specificHumidityGPerKgFahrenheit(temp_f: f64, humidity: f64, pressure_hpa: f64) f64 {
    return specificHumidityGPerKg(fahrenheitToCelsius(temp_f), humidity, pressure_hpa);
}

/// Estimate lifting condensation level height in meters from Fahrenheit temperatures.
pub fn liftingCondensationLevelMetersFahrenheit(temp_f: f64, dewpoint_f: f64) f64 {
    return liftingCondensationLevelMeters(fahrenheitToCelsius(temp_f), fahrenheitToCelsius(dewpoint_f));
}

/// Estimate cloud-base height in meters from Fahrenheit temperatures.
pub fn cloudBaseHeightMetersFahrenheit(temp_f: f64, dewpoint_f: f64) f64 {
    return cloudBaseHeightMeters(fahrenheitToCelsius(temp_f), fahrenheitToCelsius(dewpoint_f));
}

/// Estimate virtual temperature in Fahrenheit.
pub fn virtualTemperatureFahrenheit(temp_f: f64, humidity: f64, pressure_hpa: f64) f64 {
    return celsiusToFahrenheit(virtualTemperatureCelsius(fahrenheitToCelsius(temp_f), humidity, pressure_hpa));
}

/// Estimate air density in kilograms per cubic meter from a Fahrenheit temperature.
pub fn airDensityKgPerM3Fahrenheit(temp_f: f64, humidity: f64, pressure_hpa: f64) f64 {
    return airDensityKgPerM3(fahrenheitToCelsius(temp_f), humidity, pressure_hpa);
}

/// Estimate potential temperature in Fahrenheit.
pub fn potentialTemperatureFahrenheit(temp_f: f64, pressure_hpa: f64) f64 {
    return celsiusToFahrenheit(potentialTemperatureCelsius(fahrenheitToCelsius(temp_f), pressure_hpa));
}

/// Return the difference between Fahrenheit temperatures.
pub fn dewPointSpreadFahrenheit(temp_f: f64, dewpoint_f: f64) f64 {
    return temp_f - dewpoint_f;
}

/// Convert a cloud-base height from Fahrenheit inputs to feet.
pub fn cloudBaseHeightFeetFahrenheit(temp_f: f64, dewpoint_f: f64) f64 {
    return cloudBaseHeightFeet(fahrenheitToCelsius(temp_f), fahrenheitToCelsius(dewpoint_f));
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
    try std.testing.expect(isDrizzleCode(53));
    try std.testing.expect(isRainCode(82));
    try std.testing.expect(isSnowCode(85));
    try std.testing.expect(isFogCode(48));
}

test "cardinal direction" {
    try std.testing.expectEqualStrings("N", cardinalDirection(0.0));
    try std.testing.expectEqualStrings("E", cardinalDirection(90.0));
    try std.testing.expectEqualStrings("S", cardinalDirection(180.0));
    try std.testing.expectEqualStrings("W", cardinalDirection(270.0));
    try std.testing.expectEqualStrings("N", cardinalDirection(360.0));
    try std.testing.expectEqualStrings("NNW", cardinalDirection(337.5));
}

test "beaufort scale" {
    try std.testing.expectEqual(@as(u8, 0), beaufortScale(0.0));
    try std.testing.expectEqual(@as(u8, 1), beaufortScale(3.0));
    try std.testing.expectEqual(@as(u8, 6), beaufortScale(45.0));
    try std.testing.expectEqual(@as(u8, 12), beaufortScale(130.0));
    try std.testing.expectEqualStrings("Gale", beaufortDescription(8));
    try std.testing.expectEqualStrings("Unknown", beaufortDescription(13));
}

test "wind chill" {
    try std.testing.expectApproxEqAbs(@as(f64, -5.24), windChillCelsius(0.0, 20.0), 0.01);
    try std.testing.expectApproxEqAbs(@as(f64, 20.0), windChillCelsius(20.0, 30.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 5.0), windChillCelsius(5.0, 2.0), 1e-9);
}

test "heat index" {
    try std.testing.expect(heatIndexCelsius(30.0, 70.0) > 30.0);
    try std.testing.expectApproxEqAbs(@as(f64, 20.0), heatIndexCelsius(20.0, 80.0), 1e-9);
}

test "dew point" {
    try std.testing.expectApproxEqAbs(@as(f64, 9.27), dewPointCelsius(20.0, 50.0), 0.01);
    try std.testing.expectApproxEqAbs(@as(f64, 20.0), dewPointCelsius(20.0, 0.0), 1e-9);
}

test "weather descriptions" {
    try std.testing.expectEqualStrings("Dry", humidityComfort(20.0));
    try std.testing.expectEqualStrings("Comfortable", humidityComfort(45.0));
    try std.testing.expectEqualStrings("Humid", humidityComfort(70.0));
    try std.testing.expectEqualStrings("Very humid", humidityComfort(90.0));
    try std.testing.expectEqualStrings("Low", uvIndexCategory(2.0));
    try std.testing.expectEqualStrings("Extreme", uvIndexCategory(11.0));
    try std.testing.expectEqualStrings("Clear", cloudCoverDescription(5.0));
    try std.testing.expectEqualStrings("Overcast", cloudCoverDescription(100.0));
}

test "pressure conversions" {
    try std.testing.expectApproxEqAbs(@as(f64, 29.92), hPaToInHg(1013.25), 0.01);
    try std.testing.expectApproxEqAbs(@as(f64, 1013.25), inHgToHpa(29.92), 1.0);
    try std.testing.expectApproxEqAbs(@as(f64, 760.0), hPaToMmHg(1013.25), 1.0);
    try std.testing.expectApproxEqAbs(@as(f64, 1.0), hPaToAtm(1013.25), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 14.696), hPaToPsi(1013.25), 0.01);
}

test "visibility helpers" {
    try std.testing.expectApproxEqAbs(@as(f64, 5.0), metersToKilometers(5000.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 3.10685596), kilometersToMiles(5.0), 1e-6);
    try std.testing.expectEqualStrings("Excellent", visibilityDescription(12.0));
    try std.testing.expectEqualStrings("Good", visibilityDescription(7.0));
    try std.testing.expectEqualStrings("Moderate", visibilityDescription(3.0));
    try std.testing.expectEqualStrings("Poor", visibilityDescription(1.5));
    try std.testing.expectEqualStrings("Very poor", visibilityDescription(0.5));
}

test "precipitation helpers" {
    try std.testing.expectApproxEqAbs(@as(f64, 0.393700787), mmToInches(10.0), 1e-6);
    try std.testing.expectApproxEqAbs(@as(f64, 10.0), inchesToMm(0.393700787), 1e-6);
    try std.testing.expectEqualStrings("None", precipitationIntensity(0.0));
    try std.testing.expectEqualStrings("Light", precipitationIntensity(1.0));
    try std.testing.expectEqualStrings("Moderate", precipitationIntensity(5.0));
    try std.testing.expectEqualStrings("Heavy", precipitationIntensity(20.0));
    try std.testing.expectEqualStrings("Violent", precipitationIntensity(60.0));
}

test "apparent temperature" {
    try std.testing.expectApproxEqAbs(@as(f64, -5.24), apparentTemperatureCelsius(0.0, 20.0, 50.0), 0.01);
    try std.testing.expect(apparentTemperatureCelsius(30.0, 5.0, 70.0) > 30.0);
    try std.testing.expectApproxEqAbs(@as(f64, 20.0), apparentTemperatureCelsius(20.0, 30.0, 80.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 20.0), feelsLikeCelsius(20.0, 30.0, 80.0), 1e-9);
}

test "wet bulb and absolute humidity" {
    try std.testing.expectApproxEqAbs(@as(f64, 13.74), wetBulbCelsius(20.0, 50.0), 0.1);
    try std.testing.expectApproxEqAbs(@as(f64, 8.64), absoluteHumidityGPerM3(20.0, 50.0), 0.1);
    try std.testing.expectApproxEqAbs(@as(f64, 20.0), wetBulbCelsius(20.0, 0.0), 0.5);
}

test "atmospheric moisture helpers" {
    try std.testing.expectApproxEqAbs(@as(f64, 2.339), saturationVaporPressureKpa(20.0), 0.01);
    try std.testing.expectApproxEqAbs(@as(f64, 1.169), vaporPressureKpa(20.0, 50.0), 0.01);
    try std.testing.expectApproxEqAbs(@as(f64, 1.169), vaporPressureDeficitKpa(20.0, 50.0), 0.01);
    try std.testing.expectApproxEqAbs(@as(f64, 52.5), relativeHumidityFromDewPoint(20.0, 10.0), 1.0);
    try std.testing.expectApproxEqAbs(@as(f64, 7.26), mixingRatioGPerKg(20.0, 50.0, 1013.25), 0.1);
    try std.testing.expectApproxEqAbs(@as(f64, 7.21), specificHumidityGPerKg(20.0, 50.0, 1013.25), 0.1);
    try std.testing.expectApproxEqAbs(@as(f64, 1250.0), liftingCondensationLevelMeters(20.0, 10.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 1250.0), cloudBaseHeightMeters(20.0, 10.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 40.9), humidexCelsius(30.0, 70.0), 0.5);
    try std.testing.expectEqualStrings("Some discomfort", humidexCategory(35.0));
}

test "thermodynamic helpers" {
    try std.testing.expectApproxEqAbs(@as(f64, 21.3), virtualTemperatureCelsius(20.0, 50.0, 1013.25), 0.1);
    try std.testing.expectApproxEqAbs(@as(f64, 1.20), airDensityKgPerM3(20.0, 50.0, 1013.25), 0.02);
    try std.testing.expectApproxEqAbs(@as(f64, 20.0), potentialTemperatureCelsius(20.0, 1000.0), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 33.9), potentialTemperatureCelsius(20.0, 850.0), 0.2);
    try std.testing.expectApproxEqAbs(@as(f64, 10.73), dewPointSpreadCelsius(20.0, dewPointCelsius(20.0, 50.0)), 0.01);
    try std.testing.expectApproxEqAbs(@as(f64, 4101.05), cloudBaseHeightFeet(20.0, 10.0), 1.0);
}

test "derived condition helpers" {
    try std.testing.expectEqualStrings("Extreme caution", heatIndexCategory(heatIndexCelsius(30.0, 70.0)));
    try std.testing.expectEqualStrings("No heat stress", heatIndexCategory(20.0));
    try std.testing.expectEqualStrings("Moderate", windChillRisk(windChillCelsius(0.0, 20.0)));
    try std.testing.expectEqualStrings("High", windChillRisk(-30.0));
}

test "fahrenheit comfort helpers" {
    try std.testing.expectApproxEqAbs(celsiusToFahrenheit(windChillCelsius(0.0, mphToKmh(20.0))), windChillFahrenheit(32.0, 20.0), 1e-9);
    try std.testing.expect(windChillFahrenheit(32.0, 20.0) < 32.0);
    try std.testing.expect(heatIndexFahrenheit(86.0, 70.0) > 86.0);
    try std.testing.expectApproxEqAbs(celsiusToFahrenheit(dewPointCelsius(20.0, 50.0)), dewPointFahrenheit(68.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(celsiusToFahrenheit(wetBulbCelsius(20.0, 50.0)), wetBulbFahrenheit(68.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(windChillFahrenheit(32.0, 20.0), apparentTemperatureFahrenheit(32.0, 20.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(apparentTemperatureFahrenheit(32.0, 20.0, 50.0), feelsLikeFahrenheit(32.0, 20.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(celsiusToFahrenheit(humidexCelsius(30.0, 70.0)), humidexFahrenheit(86.0, 70.0), 1e-9);
}

test "fahrenheit moisture and thermodynamic helpers" {
    try std.testing.expectApproxEqAbs(absoluteHumidityGPerM3(fahrenheitToCelsius(68.0), 50.0), absoluteHumidityGPerM3Fahrenheit(68.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(saturationVaporPressureKpa(fahrenheitToCelsius(68.0)), saturationVaporPressureKpaFahrenheit(68.0), 1e-9);
    try std.testing.expectApproxEqAbs(vaporPressureKpa(fahrenheitToCelsius(68.0), 50.0), vaporPressureKpaFahrenheit(68.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(vaporPressureDeficitKpa(fahrenheitToCelsius(68.0), 50.0), vaporPressureDeficitKpaFahrenheit(68.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(relativeHumidityFromDewPoint(fahrenheitToCelsius(68.0), fahrenheitToCelsius(50.0)), relativeHumidityFromDewPointFahrenheit(68.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(mixingRatioGPerKg(fahrenheitToCelsius(68.0), 50.0, 1013.25), mixingRatioGPerKgFahrenheit(68.0, 50.0, 1013.25), 1e-9);
    try std.testing.expectApproxEqAbs(specificHumidityGPerKg(fahrenheitToCelsius(68.0), 50.0, 1013.25), specificHumidityGPerKgFahrenheit(68.0, 50.0, 1013.25), 1e-9);
    try std.testing.expectApproxEqAbs(liftingCondensationLevelMeters(fahrenheitToCelsius(68.0), fahrenheitToCelsius(50.0)), liftingCondensationLevelMetersFahrenheit(68.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(cloudBaseHeightMeters(fahrenheitToCelsius(68.0), fahrenheitToCelsius(50.0)), cloudBaseHeightMetersFahrenheit(68.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(celsiusToFahrenheit(virtualTemperatureCelsius(fahrenheitToCelsius(68.0), 50.0, 1013.25)), virtualTemperatureFahrenheit(68.0, 50.0, 1013.25), 1e-9);
    try std.testing.expectApproxEqAbs(airDensityKgPerM3(fahrenheitToCelsius(68.0), 50.0, 1013.25), airDensityKgPerM3Fahrenheit(68.0, 50.0, 1013.25), 1e-9);
    try std.testing.expectApproxEqAbs(celsiusToFahrenheit(potentialTemperatureCelsius(fahrenheitToCelsius(68.0), 1013.25)), potentialTemperatureFahrenheit(68.0, 1013.25), 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 18.0), dewPointSpreadFahrenheit(68.0, 50.0), 1e-9);
    try std.testing.expectApproxEqAbs(cloudBaseHeightFeet(fahrenheitToCelsius(68.0), fahrenheitToCelsius(50.0)), cloudBaseHeightFeetFahrenheit(68.0, 50.0), 1e-9);
}
