# One of a user's private notes on a verse. A deleted note keeps its row with a blank title and body, so other
# devices learn of it.
class VerseNote < ApplicationRecord
  belongs_to :user

  validates :verse_key,
            format: { with: /\A(?:[1-9]|[1-9]\d|10\d|11[0-4]):[1-9]\d{0,2}\z/, message: "must look like 17:30" }
  validates :title, length: { maximum: 200 }
  validates :body, length: { maximum: 10_000 }
  validates :edited_at, presence: true

  # The one note apps from before there could be several see and edit: the verse's oldest that isn't deleted.
  def self.primary(notes)
    notes.min_by { |note| [ note.deleted? ? 1 : 0, note.created_at, note.id ] }
  end

  def deleted?
    title.blank? && body.blank?
  end

  def as_json(_options = {})
    {
      id: id,
      verse_key: verse_key,
      title: title,
      body: body,
      edited_at: edited_at&.iso8601(3),
      created_at: created_at&.iso8601(3),
      updated_at: updated_at
    }
  end
end
