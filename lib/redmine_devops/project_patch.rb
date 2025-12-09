module RedmineDevops
  module ProjectPatch
    def self.included(base)
      base.class_eval do
        has_one :devops_setting, dependent: :destroy
      end
    end
  end
end

unless Project.included_modules.include?(RedmineDevops::ProjectPatch)
  Project.send(:include, RedmineDevops::ProjectPatch)
end

