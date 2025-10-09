require 'rails_helper'

RSpec.describe "Forecasts", type: :request do
  describe "POST /forecast" do
    it "returns bad request when address missing" do
      post '/forecast', params: {}
      expect(response).to have_http_status(:bad_request)
    end

    it "returns forecast JSON when address provided (stubbed services)" do
      allow_any_instance_of(GeocodeService).to receive(:call).and_return({
        success: true, lat: 37.422, lon: -122.084, zip: "94043"
      })
      allow_any_instance_of(WeatherService).to receive(:call).and_return({
        success: true,
        current: { temp: 20.0, feels_like: 19.0, weather: [ { main: "Clouds", description: "broken clouds" } ] },
        daily: []
      })

      post '/forecast', params: { address: "1600 Amphitheatre Parkway" }
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["zip"]).to eq("94043")
      expect(body["current"]["temp"]).to eq(20.0)
      expect(body["cached"]).to eq(false)
    end
  end
end
