class ChatsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_companion_exists

  def index
    @companion = current_user.companion
    @messages = @companion.messages.order(created_at: :asc)
    @message = @companion.messages.build
  end

  def create
    @companion = current_user.companion
    @message = @companion.messages.build(message_params.merge(is_user: true))
    if @message.save
      user_message = @message.content.to_s
      Rails.logger.info("User message: #{user_message}")
      bot_response = GoogleAiService.new(@companion).generate_response(user_message)
      @companion.messages.create!(content: bot_response, is_user: false)
      redirect_to chat_path, notice: 'Message sent!'
    else
      @messages = @companion.messages.order(created_at: :asc)
      render :index, status: :unprocessable_entity
    end
  end

  private

  def message_params
    params.require(:message).permit(:content)
  end

  def ensure_companion_exists
    redirect_to new_companion_path, alert: 'Please create a companion first!' unless current_user.companion
  end
end