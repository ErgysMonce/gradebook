class Instructor < User
  has_many :courses, dependent: :restrict_with_error
end
