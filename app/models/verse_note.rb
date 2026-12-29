# A user's private note on a verse. A cleared note keeps its row with a blank body, so other devices learn of it.
class VerseNote < ApplicationRecord
  belongs_to :user

  validates :verse_key,
            format: { with: /\A(?:[1-9]|[1-9]\d|10\d|11[0-4]):[1-9]\d{0,2}\z/, message: "must look like 17:30" },
            uniqueness: { scope: :user_id }
  validates :body, length: { maximum: 10_000 }
  validates :edited_at, presence: true

  def as_json(_options = {})
    {
      id: id,
      verse_key: verse_key,
      body: body,
      edited_at: edited_at&.iso8601(3),
      created_at: created_at,
      updated_at: updated_at
    }
  end
end
