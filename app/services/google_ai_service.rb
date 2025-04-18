require 'httparty'

class GoogleAiService
  include HTTParty
  base_uri 'https://generativelanguage.googleapis.com/v1beta'

  def initialize(message_content, personality_prompt)
    @message_content = message_content
    @personality_prompt = personality_prompt
    @api_key = ENV['GOOGLE_API_KEY']
  end

  def call
    response = self.class.post(
      "/models/gemini-1.5-flash:generateContent?key=#{@api_key}",
      headers: { 'Content-Type' => 'application/json' },
      body: {
        contents: [
          {
            parts: [
              { text: "#{@personality_prompt}\nUser: #{@message_content}" }
            ]
          }
        ]
      }.to_json
    )

    if response.success?
      content = response.dig('candidates', 0, 'content', 'parts', 0, 'text')
      { success: true, message: content }
    else
      { success: false, error: response['error'] || 'Unknown error' }
    end
  end
end