class ChatsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_companion_and_message, only: [:create]

  def index
    @companion = current_user.companion
    @messages = @companion ? @companion.messages.order(created_at: :asc) : []
    @message = Message.new
  end

  def create
    if @message.save
      response = GoogleAiService.new(@message.content, build_personality_prompt).call
      if response[:success]
        @companion.messages.create(content: response[:message], is_user: false)
      else
        @message.destroy
        flash[:alert] = "Failed to get a response from the AI. Please try again."
      end
    else
      flash[:alert] = "Message cannot be blank."
    end
    redirect_to chat_path
  end

  private

  def set_companion_and_message
    @companion = current_user.companion
    unless @companion
      flash[:alert] = "Please create a companion first."
      redirect_to new_companion_path and return
    end
    @message = @companion.messages.build(message_params.merge(is_user: true))
  end

  def message_params
    params.require(:message).permit(:content)
  end

  def build_personality_prompt
    traits = @companion.personality_traits&.strip
    if traits.blank?
      "You are a friendly AI companion who responds in a warm, conversational tone."
    else
      "You are an AI companion with the following personality traits: #{traits}. Respond in a way that reflects these traits."
    end
  end
end