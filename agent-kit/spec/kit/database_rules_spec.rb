require "rails_helper"

# Rules in AGENTS.md that the schema can prove. List a deliberate exception with its reason.
RSpec.describe "Database rules" do
  # "table.column" => "why it has no foreign key"
  no_foreign_key = {}

  connection = ActiveRecord::Base.connection
  tables = connection.tables - [ActiveRecord::Base.schema_migrations_table_name, ActiveRecord::Base.internal_metadata_table_name]

  tables.reject { |table| table.start_with?("solid_") }.each do |table|
    references = connection.columns(table).select { |column| column.name.end_with?("_id") && column.type.in?(%i[integer uuid]) }

    references.map(&:name).each do |column|
      next if no_foreign_key.key?("#{table}.#{column}")

      it "#{table}.#{column} has a foreign key" do
        expect(connection.foreign_keys(table).flat_map { |key| Array(key.column) }).to include(column)
      end

      it "#{table}.#{column} has an index that starts with it" do
        expect(connection.indexes(table).map { |index| Array(index.columns).first }).to include(column)
      end
    end
  end

  it "enqueues jobs only after the transaction commits" do
    expect(ApplicationJob.enqueue_after_transaction_commit).to be(true)
  end
end
