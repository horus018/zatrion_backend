class Api::V1::IndexController < ActionController::API
  def index
  end

  def create
    chat = Chat.first || Chat.create!

    message = chat.messages.create!(content: params[:message], role: "user")

    AiResponseJob.perform_later(message.id)

    render json: { state: "processing", message_id: message.id, chat_id: chat.id }, status: :accepted
  end

  def show
    chat = Chat.find_by(id: params[:id]) || Chat.first || Chat.create!
    
    if chat.messages.empty?
      chat.messages.create!(
        role: "assistant", 
        content: "Welcome, traveler! This is a simple interactive text-based RPG designed to help you practice and improve your English. I am your Game Master, and our entire adventure will be in English.\n\nTo begin our journey, please tell me: what is your character's class?"
      )
    end
    
    messages = chat.messages.order(created_at: :asc).map do |m|
      { id: m.id, role: m.role, content: m.content, created_at: m.created_at }
    end

    render json: { chat_id: chat.id, messages: messages }
  end
end
