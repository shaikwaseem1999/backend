require 'httparty'

class WeatherService
  OPENWEATHER_URL = "https://api.openweathermap.org/data/2.5/onecall"

  def initialize(lat, lon)
    @lat = lat
    @lon = lon
    @api_key = ENV['OPENWEATHER_API_KEY']
  end

  def call
    return { success: false, message: "missing OPENWEATHER_API_KEY" } if @api_key.blank?

    resp = HTTParty.get(OPENWEATHER_URL, query: {
      lat: @lat,
      lon: @lon,
      exclude: "minutely,alerts",
      units: "metric",
      appid: @api_key
    })

    return { success: false, message: "openweather error #{resp.code}" } unless resp.code == 200

    data = resp.parsed_response
    current = {
      temp: data["current"]["temp"],
      feels_like: data["current"]["feels_like"],
      weather: data["current"]["weather"].map { |w| { main: w["main"], description: w["description"] } }
    }

    daily = data["daily"].first(7).map do |d|
      {
        dt: Time.at(d["dt"]).iso8601,
        temp: { min: d["temp"]["min"], max: d["temp"]["max"] },
        weather: d["weather"].map { |w| { main: w["main"], description: w["description"] } }
      }
    end

    { success: true, current: current, daily: daily }
  rescue StandardError => e
    { success: false, message: e.message }
  end
end
