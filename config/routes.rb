Rails.application.routes.draw do
  post '/forecast', to: 'forecasts#create'
end
