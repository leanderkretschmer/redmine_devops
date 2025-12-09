module RedmineDevops
  module IssuePatch
    def self.included(base)
      base.class_eval do
        has_many :commit_references, dependent: :destroy
      end
    end
  end
end

unless Issue.included_modules.include?(RedmineDevops::IssuePatch)
  Issue.send(:include, RedmineDevops::IssuePatch)
end

