class ForecastsController < ApplicationController
  # POST /forecast
  # body: { "address": "1600 Amphitheatre Parkway, Mountain View, CA" }
  def create
    address = params[:address].to_s.strip
    if address.blank?
      return render json: { error: "address required" }, status: :bad_request
    end

    # Resolve to zip code
    geocode = GeocodeService.new(address).call
    unless geocode[:success]
      return render json: { error: "could not geocode address", reason: geocode[:message] }, status: :unprocessable_entity
    end

    zip = geocode[:zip] || geocode[:postal] || geocode[:postcode] || geocode[:city] || "unknown"

    # Cached or fetch
    cache_key = "forecast:#{zip}"
    cached = Rails.cache.read(cache_key)
    if cached.present?
      cached[:cached] = true
      return render json: cached
    end

    weather = WeatherService.new(geocode[:lat], geocode[:lon]).call
    unless weather[:success]
      return render json: { error: "weather fetch failed", reason: weather[:message] }, status: :bad_gateway
    end

    payload = {
      address: address,
      zip: zip,
      lat: geocode[:lat],
      lon: geocode[:lon],
      current: weather[:current],
      daily: weather[:daily],
      cached: false
    }

    Rails.cache.write(cache_key, payload, expires_in: 30.minutes)
    render json: payload
  end
end
