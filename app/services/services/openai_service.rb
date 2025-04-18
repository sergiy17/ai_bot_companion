require 'openai'

class OpenaiService
  def initialize(companion)
    @companion = companion
    @client = OpenAI::Client.new(access_token: ENV['OPENAI_API_KEY'])
    @personality_prompt = build_personality_prompt
  end

  def generate_response(user_message)
    response = @client.chat(
      parameters: {
        model: 'gpt-4o-mini',
        messages: [
          { role: 'system', content: @personality_prompt },
          { role: 'user', content: user_message }
        ],
        temperature: 0.7,
        max_tokens: 200
      }
    )
    response.dig('choices', 0, 'message', 'content')&.strip || 'Sorry, I couldn’t respond. Try again!'
  rescue StandardError => e
    Rails.logger.error("OpenAI API error: #{e.message}")
    'Sorry, I’m having trouble responding right now.'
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