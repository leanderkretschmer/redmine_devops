class CreateDevopsSettings < ActiveRecord::Migration[5.2]
  def change
    create_table :devops_settings do |t|
      t.references :project, null: false, foreign_key: true
      t.text :github_config
      t.text :gitlab_config
      t.text :jenkins_config
      t.text :zabbix_config
      t.text :uptimekuma_config
      t.timestamps
    end

    add_index :devops_settings, :project_id, unique: true
  end
end

