import Foundation

// MARK: - Domain Model

extension SkiArea {
    struct Weather: Sendable {
        var temperature: Double
        var snowDepth: Double
        var weatherCode: Int
        var fetchedAt: Date

        var weatherDescription: String {
            switch weatherCode {
            case 0: "Clear sky"
            case 1: "Mainly clear"
            case 2: "Partly cloudy"
            case 3: "Overcast"
            case 45, 48: "Fog"
            case 51, 53, 55: "Drizzle"
            case 56, 57: "Freezing drizzle"
            case 61, 63, 65: "Rain"
            case 66, 67: "Freezing rain"
            case 71, 73, 75: "Snowfall"
            case 77: "Snow grains"
            case 80, 81, 82: "Rain showers"
            case 85, 86: "Snow showers"
            case 95: "Thunderstorm"
            case 96, 99: "Thunderstorm with hail"
            default: "Unknown"
            }
        }

        var weatherIcon: String {
            switch weatherCode {
            case 0: "sun.max"
            case 1, 2, 3: "cloud"
            case 45, 48: "cloud.fog"
            case 51, 53, 55, 56, 57: "cloud.drizzle"
            case 61, 63, 65, 66, 67: "cloud.rain"
            case 71, 73, 75, 77, 85, 86: "cloud.snow"
            case 80, 81, 82: "cloud.heavyrain"
            case 95, 96, 99: "cloud.bolt"
            default: "questionmark"
            }
        }

        var snowDepthCentimeters: Double {
            snowDepth * 100
        }

        /// 0.0 at 0 cm, 1.0 at 100+ cm
        var snowDepthFraction: Double {
            min(snowDepthCentimeters / 100.0, 1.0)
        }
    }
}

// MARK: - DTO

enum OpenMeteoResponse: Sendable {
    struct Root: Decodable, Sendable {
        var current: Current
    }

    struct Current: Decodable, Sendable {
        var temperature2m: Double
        var snowDepth: Double
        var weatherCode: Int

        enum CodingKeys: String, CodingKey {
            case temperature2m = "temperature_2m"
            case snowDepth = "snow_depth"
            case weatherCode = "weather_code"
        }
    }

    static func map(_ dto: Root) -> SkiArea.Weather {
        SkiArea.Weather(
            temperature: dto.current.temperature2m,
            snowDepth: dto.current.snowDepth,
            weatherCode: dto.current.weatherCode,
            fetchedAt: .now
        )
    }
}
