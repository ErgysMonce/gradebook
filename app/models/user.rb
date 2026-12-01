# Instructors and students are both users (one table, `type` column = 'Instructor' or 'Student'),
# so the rules below are written once and an email is unique over all of them.
class User < ApplicationRecord
  has_secure_password

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]{2,}\z/i
  VALID_PASSWORD_REGEX = /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}\z/

  before_validation :downcase_email

  validates :name, presence: true, length: { maximum: 30 }
  validates :surname, presence: true, length: { maximum: 30 }
  validates :email, presence: true, uniqueness: true,
                    format: { with: VALID_EMAIL_REGEX, message: 'is not a valid email address' }
  # a missing password is reported by has_secure_password; nil means "not changed"
  validates :password, allow_nil: true,
                       format: { with: VALID_PASSWORD_REGEX,
                                 message: 'must have at least 8 characters, an uppercase letter, a lowercase letter and a digit' }
  validate :full_name_at_most_50

  def self.authenticate(params)
    user = User.find_by_email(params[:email].to_s.strip.downcase)
    user if user && user.authenticate(params[:password].to_s)
  end

  def full_name
    "#{name} #{surname}"
  end

  # 'instructor' or 'student'
  def role
    type.downcase
  end

  def instructor?
    type == 'Instructor'
  end

  def student?
    type == 'Student'
  end

  # never send the password digest in JSON
  def as_json(options = {})
    super(options.merge(except: [:password_digest, :type]))
  end

  private

  def downcase_email
    self.email = email.strip.downcase if email
  end

  def full_name_at_most_50
    if "#{name}#{surname}".length > 50
      errors.add(:base, 'Name and surname together must not exceed 50 characters')
    end
  end
end
