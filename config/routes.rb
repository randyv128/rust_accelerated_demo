Rails.application.routes.draw do
  get "search/index"
  
  # JSON Humanization endpoints for benchmarking
  get "search/ruby_humanize", to: "search#ruby_humanize"
  get "search/rust_humanize", to: "search#rust_humanize"
  get "search/benchmark", to: "search#benchmark"
  
  # JSON Serialization endpoints for benchmarking
  get "search/ruby_json_serialize", to: "search#ruby_json_serialize"
  get "search/rust_json_serialize", to: "search#rust_json_serialize"
  
  # Fair comparison: same transformations, Rails JSON serializer
  get "search/ruby_transform_json", to: "search#ruby_transform_json"
  get "search/rust_transform_json", to: "search#rust_transform_json"
  
  # Pure Rust pipeline: no Rails JSON serialization
  get "search/rust_direct_json", to: "search#rust_direct_json"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
