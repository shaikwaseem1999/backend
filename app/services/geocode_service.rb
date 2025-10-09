# Simple Nominatim OSM geocoding using HTTParty - no API key required (observe rate limits)
require 'httparty'

class GeocodeService
  NOMINATIM_URL = "https://nominatim.openstreetmap.org/search"

  def initialize(address)
    @address = address
  end

  def call
    resp = HTTParty.get(NOMINATIM_URL, query: {
      q: @address,
      format: "json",
      addressdetails: 1,
      limit: 1
    }, headers: { "User-Agent" => "AppleCodingAssessment/1.0 (contact@example.com)" })

    if resp.code != 200 || resp.parsed_response.empty?
      return { success: false, message: "no results" }
    end

    d = resp.parsed_response.first
    addr = d["address"] || {}
    {
      success: true,
      lat: d["lat"].to_f,
      lon: d["lon"].to_f,
      zip: addr["postcode"],
      postal: addr["postcode"],
      city: addr["city"] || addr["town"] || addr["village"]
    }
  rescue StandardError => e
    { success: false, message: e.message }
  end
end
