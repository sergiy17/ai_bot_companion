class CompanionsController < ApplicationController
  before_action :authenticate_user!

  def new
    if current_user.companion
      redirect_to chat_path, notice: 'You already have a companion!'
      return
    end
    @companion = current_user.build_companion
    @personality_traits = {
      'funny' => 'Loves to make you laugh.',
      'empathetic' => 'Always there to listen.',
      'adventurous' => 'Excited about exploring.'
    }
  end

  def create
    @companion = current_user.build_companion(companion_params)
    if @companion.save
      redirect_to chat_path, notice: 'Companion created successfully!'
    else
      @personality_traits = {
        'funny' => 'Loves to make you laugh.',
        'empathetic' => 'Always there to listen.',
        'adventurous' => 'Excited about exploring.'
      }
      render :new, status: :unprocessable_entity
    end
  end

  private

  def companion_params
    params.require(:companion).permit(personality_traits: [])
  end
end