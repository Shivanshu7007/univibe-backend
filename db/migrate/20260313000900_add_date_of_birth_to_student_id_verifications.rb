class AddDateOfBirthToStudentIdVerifications < ActiveRecord::Migration[8.1]
  def change
    add_column :student_id_verifications, :date_of_birth, :string
  end
end
