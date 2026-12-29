class CreateVerseNotes < ActiveRecord::Migration[8.1]
  def change
    create_table :verse_notes, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid, index: false
      t.string :verse_key, null: false
      t.text :body, null: false, default: ""
      t.datetime :edited_at, null: false
      t.timestamps
    end

    add_index :verse_notes, [ :user_id, :verse_key ], unique: true
  end
end
