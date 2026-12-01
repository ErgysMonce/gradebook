# Instructors and students share one table (single-table inheritance through
# the `type` column), so the unique index on email covers both kinds of users.
class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :type,            null: false
      t.string :name,            null: false
      t.string :surname,         null: false
      t.string :email,           null: false
      t.string :password_digest, null: false

      t.timestamps
    end
    add_index :users, :email, unique: true
    add_index :users, :type
  end
end
