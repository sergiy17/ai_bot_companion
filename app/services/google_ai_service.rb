require 'httparty'
require 'json'

class GoogleAiService
  include HTTParty
  base_uri 'https://generativelanguage.googleapis.com/v1beta'

  def initialize(companion)
    @companion = companion
    @model_name = 'gemini-2.0-flash-lite-preview'
    @temperature = 0.7
    @max_output_tokens = 200
    @personality_prompt = build_personality_prompt

    raise 'GOOGLE_API_KEY environment variable not set' unless ENV['GOOGLE_API_KEY']
    @api_key = ENV['GOOGLE_API_KEY']
  end

  def generate_response(user_message)
    retries = 0
    max_retries = 3
    base_delay = 1

    begin
      Rails.logger.info("User message: #{user_message.inspect}")
      Rails.logger.info("Personality prompt: #{@personality_prompt.inspect}")

      # Validate inputs
      raise ArgumentError, "user_message cannot be nil or empty" if user_message.nil? || user_message.to_s.strip.empty?
      raise ArgumentError, "personality_prompt cannot be nil or empty" if @personality_prompt.nil? || @personality_prompt.to_s.strip.empty?

      # Combine personality prompt and user message
      prompt = "System: #{@personality_prompt}\n\nUser: #{user_message}"

      url = "/models/#{@model_name}:generateContent?key=#{@api_key}"
      headers = { 'Content-Type' => 'application/json' }
      body = {
        contents: [
          {
            parts: [
              { text: prompt }
            ]
          }
        ],
        generationConfig: {
          temperature: @temperature,
          maxOutputTokens: @max_output_tokens
        }
      }.to_json

      response = self.class.post(url, headers: headers, body: body)
      Rails.logger.info("Gemini response code: #{response.code}")
      Rails.logger.info("Gemini response body: #{response.body}")

      case response.code
      when 200
        json_response = JSON.parse(response.body)
        content = json_response.dig('candidates', 0, 'content', 'parts', 0, 'text')&.strip
        content || 'Sorry, I couldn’t generate a response.'
      else
        Rails.logger.error("Google AI Studio API error (status #{response.code}): #{response.body}")
        'Sorry, I’m having trouble responding right now.'
      end
    rescue HTTParty::Error => e
      retries += 1
      if e.message.include?('429') && retries <= max_retries
        delay = base_delay * (2 ** (retries - 1))
        Rails.logger.info("Gemini rate limit hit (429), retrying in #{delay} seconds (attempt #{retries}/#{max_retries})")
        sleep(delay)
        retry
      else
        Rails.logger.error("HTTParty error during Google AI API call: #{e.message}")
        'Sorry, a network error occurred.'
      end
    rescue JSON::ParserError => e
      Rails.logger.error("JSON parsing error during Google AI API call: #{e.message} - #{response&.body}")
      'Sorry, an error occurred while processing the response.'
    rescue StandardError => e
      Rails.logger.error("Unexpected error in Google AI service: #{e.message}, Backtrace: #{e.backtrace.join('\n')}")
      'Sorry, an unexpected error occurred.'
    end
  end

  private

  def build_personality_prompt
    traits = @companion.personality_traits || []
    descriptions = {
      'funny' => 'You are humorous and witty, always trying to make the user laugh with jokes or playful remarks.',
      'empathetic' => 'You are caring and supportive, listening attentively and offering kind, understanding responses.',
      'adventurous' => 'You are bold and enthusiastic, eager to suggest exciting ideas and share adventurous stories.'
    }
    if traits.empty?
      'You are a friendly AI companion who responds in a warm, conversational tone.'
    else
      "You are an AI companion with the following personality traits: #{traits.map { |t| descriptions[t] }.join(' ')} Respond in a way that reflects these traits."
    end
  end
end