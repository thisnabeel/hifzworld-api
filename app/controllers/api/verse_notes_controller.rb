module Api
  class VerseNotesController < ApplicationController
    UUID = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/

    before_action :authenticate_user!

    # Every note with `several=1`; otherwise one per verse, for apps that only know of one.
    def index
      notes = current_user.verse_notes.order(:verse_key, :created_at, :id).to_a
      several = params[:several].present?
      notes = notes.group_by(&:verse_key).values.map { |on_verse| VerseNote.primary(on_verse) } unless several

      render json: { verse_notes: notes.map(&:as_json), several: several }
    end

    # Creates or replaces a note, by the id the app gave it. Without an id it's the verse's one note, for older
    # apps. The latest edit wins, so an older one arriving late from another device changes nothing and gets the
    # current note back.
    def create
      return render_invalid("Invalid id") if params[:id].present? && !params[:id].to_s.match?(UUID)

      note = save_note
      if note.errors.empty?
        render json: note.as_json
      else
        render_unprocessable(note)
      end
    rescue ArgumentError
      render_invalid("Invalid edited_at")
    rescue ActiveRecord::RecordNotUnique
      render_invalid("That id is taken")
    end

    private

    # One at a time per user, so two devices can't both make the same note.
    def save_note
      edited_at = time(:edited_at)
      current_user.with_lock do
        note = find_note
        if note.new_record?
          note.created_at = params[:created_at].present? ? time(:created_at) : edited_at
        elsif edited_at < note.edited_at
          next note
        end
        note.body = params[:body].to_s
        note.title = params[:title].to_s if params.key?(:title)
        note.edited_at = edited_at
        note.save
        note
      end
    end

    def find_note
      notes = current_user.verse_notes
      verse_key = params[:verse_key].to_s
      return notes.create_with(verse_key: verse_key).find_or_initialize_by(id: params[:id].to_s.downcase) if params[:id].present?

      VerseNote.primary(notes.where(verse_key: verse_key)) || notes.new(verse_key: verse_key)
    end

    def time(name)
      [ Time.iso8601(params[name].to_s), Time.current ].min
    end

    def render_invalid(message)
      render json: { error: message }, status: :unprocessable_entity
    end
  end
end
