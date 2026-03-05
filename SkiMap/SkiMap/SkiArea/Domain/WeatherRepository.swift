import Foundation

@MainActor
@Observable
final class WeatherRepository {
    private(set) var weatherBySkiAreaID: [String: SkiArea.Weather] = [:]

    private var inFlightRequests: Set<String> = []

    func weather(for skiAreaID: String) -> SkiArea.Weather? {
        weatherBySkiAreaID[skiAreaID]
    }

    func hasWeather(for skiAreaID: String) -> Bool {
        weatherBySkiAreaID[skiAreaID] != nil
    }

    func fetchWeather(for skiArea: SkiArea.Item) async {
        guard weatherBySkiAreaID[skiArea.id] == nil,
              !inFlightRequests.contains(skiArea.id) else { return }

        inFlightRequests.insert(skiArea.id)
        defer { inFlightRequests.remove(skiArea.id) }

        do {
            let response = try await Self.requestWeather(
                latitude: skiArea.latitude,
                longitude: skiArea.longitude
            )
            weatherBySkiAreaID[skiArea.id] = OpenMeteoResponse.map(response)
        } catch {
            // Silently skip failed requests; marker stays red
        }
    }

    private static func requestWeather(
        latitude: Double,
        longitude: Double
    ) async throws -> OpenMeteoResponse.Root {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: "\(latitude)"),
            URLQueryItem(name: "longitude", value: "\(longitude)"),
            URLQueryItem(name: "current", value: "temperature_2m,weather_code,snow_depth"),
        ]

        let (data, _) = try await URLSession.shared.data(from: components.url!)
        return try JSONDecoder().decode(OpenMeteoResponse.Root.self, from: data)
    }
}
