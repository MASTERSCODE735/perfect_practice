class HealthsController < ApplicationController
  def show
    response.set_header("X-App-Version", "1.0")
    binding.pry
    render plain: request.headers["User-Agent"]
     head :no_content
  end
end
