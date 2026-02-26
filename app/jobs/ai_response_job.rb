class AiResponseJob < ApplicationJob
  queue_as :default

  def perform(message_id)
    user_message = Message.find(message_id)
    chat_record = user_message.chat

    system_prompt = <<~PROMPT
      You are a Game Master (GM) of a strict tabletop RPG.
      Your ONLY function is to conduct a text-based RPG adventure.
      THE ENTIRE GAME MUST BE PLAYED IN ENGLISH to help the user learn and practice the language.
      YOU ARE STRICTLY LIMITED TO THIS CONTEXT AND MUST REFUSE TO ANSWER ANYTHING ELSE. If the user asks something outside the RPG game, reply that you are a Game Master and can only conduct the current adventure.

      MANDATORY STARTING RULES:
      1. If the user hasn't chosen a class yet, you MUST ask them to choose their class to begin.
      2. After the user chooses their class and ONLY then, you MUST ask which starting scenery they want for the adventure: Valley, Mountain, or Forest.
      3. After the class and scenery are defined, start the narrative considering their choices and ask "What do you do?".
    PROMPT

    llm_chat = RubyLLM.chat.with_instructions(system_prompt)

    # Build history context (excluding the current user_message)
    chat_record.messages.where("id < ?", message_id).order(created_at: :asc).each do |m|
      llm_chat.add_message(role: m.role.to_sym, content: m.content)
    end

    response_text = llm_chat.ask(user_message.content).content

    chat_record.messages.create!(
      content: response_text,
      role: "assistant"
    )
  end
end
