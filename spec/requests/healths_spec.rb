require 'rails_helper'

RSpec.describe "Healths", type: :request do
  it "reads health show headers" do
    get "/health"  # Assumes healths(:one) fixture exists
    expect(response.headers["X-App-Version"]).to eq("1.0")
  end
end
