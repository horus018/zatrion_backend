RubyLLM.configure do |config|
  # config.openai_api_key = ENV["OPENAI_API_KEY_ADMIN"] || Rails.application.credentials.dig(:openai_api_key)
  # config.default_model = "gpt-4.1-nano"
  config.gemini_api_key = ENV["GEMINI_API_KEY"] || Rails.application.credentials.dig(:gemini_api_key)
  config.default_model = "gemini-3-flash-preview"

  # Use the new association-based acts_as API (recommended)
  config.use_new_acts_as = true
end
