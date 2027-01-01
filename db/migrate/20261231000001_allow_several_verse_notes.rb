class AllowSeveralVerseNotes < ActiveRecord::Migration[8.1]
  def change
    add_column :verse_notes, :title, :string, null: false, default: ""
    remove_index :verse_notes, [ :user_id, :verse_key ], unique: true
    add_index :verse_notes, [ :user_id, :verse_key ]
  end
end
