module Api
  class VerseNotesController < ApplicationController
    before_action :authenticate_user!

    def index
      render json: { verse_notes: current_user.verse_notes.order(:verse_key).map(&:as_json) }
    end

    # Creates or replaces the user's note on a verse. The latest edit wins, so an older one arriving late
    # from another device changes nothing and gets the current note back.
    def create
      edited_at = [ Time.iso8601(params[:edited_at].to_s), Time.current ].min
      note = save_note(params[:verse_key].to_s, params[:body].to_s, edited_at)

      if note.errors.empty?
        render json: note.as_json
      else
        render_unprocessable(note)
      end
    rescue ArgumentError
      render json: { error: "Invalid edited_at" }, status: :unprocessable_entity
    end

    private

    def save_note(verse_key, body, edited_at)
      attempts ||= 0
      note = current_user.verse_notes.find_or_initialize_by(verse_key: verse_key)
      if note.new_record?
        note.update(body: body, edited_at: edited_at)
      else
        note.with_lock { note.update(body: body, edited_at: edited_at) if edited_at >= note.edited_at }
      end
      # Another device made the note between the lookup and the save.
      raise ActiveRecord::RecordNotUnique if note.errors.of_kind?(:verse_key, :taken)

      note
    rescue ActiveRecord::RecordNotUnique
      (attempts += 1) < 3 ? retry : raise
    end
  end
end
