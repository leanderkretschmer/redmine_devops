class CreateDevopsSettings < ActiveRecord::Migration[5.2]
  def change
    create_table :devops_settings do |t|
      t.integer :project_id, null: false
      t.text :github_config
      t.text :gitlab_config
      t.text :jenkins_config
      t.text :zabbix_config
      t.text :uptimekuma_config
      t.timestamps
    end

    add_index :devops_settings, :project_id, unique: true
    add_foreign_key :devops_settings, :projects, column: :project_id
  end
end

