class CompanionsController < ApplicationController
  before_action :authenticate_user!

  def new
    @companion = Companion.new
  end

  def create
    @companion = current_user.build_companion(companion_params)
    if @companion.save
      redirect_to chat_path, notice: "Companion created successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def companion_params
    params.require(:companion).permit(:personality_traits)
  end
end