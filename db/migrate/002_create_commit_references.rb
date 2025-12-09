class CreateCommitReferences < ActiveRecord::Migration[5.2]
  def change
    create_table :commit_references do |t|
      t.references :project, null: false, foreign_key: true
      t.references :issue, null: true, foreign_key: true
      t.string :commit_hash, null: false
      t.string :repository_type, null: false
      t.string :repository_url, null: false
      t.string :author_name
      t.text :message
      t.datetime :committed_at
      t.timestamps
    end

    add_index :commit_references, [:project_id, :commit_hash]
    add_index :commit_references, :issue_id
    add_index :commit_references, :repository_type
  end
end

