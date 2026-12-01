Rails.application.routes.draw do
  root to: redirect('/welcome')

  # public
  get 'welcome' => 'welcome#index', as: 'welcome'
  get 'welcome/courses/:id/statistics' => 'welcome#statistics', as: 'course_statistics'

  # login / logout
  get 'login' => 'sessions#new', as: 'login'
  post 'login' => 'sessions#create'
  delete 'logout' => 'sessions#destroy', as: 'logout'

  # instructor
  get 'instructor' => 'instructors#home', as: 'instructor_home'
  resource :profile, only: [:show, :edit, :update]

  resources :students do
    # API: transcript of a student (JSON)
    get 'transcript' => 'transcripts#show', on: :member, defaults: { format: :json }
  end

  resources :courses do
    resources :assessment_items, except: [:index, :show]
    # class roster: list / add / remove students (no update)
    resources :enrollments, only: [:index, :create, :destroy] do
      resources :grades, except: [:show]
    end
  end

  # API: submit a list of grades (JSON)
  post 'grade_submissions' => 'grade_submissions#create', as: 'grade_submissions', defaults: { format: :json }

  # student
  get 'student' => 'my_courses#index', as: 'student_home'
  get 'student/courses/:id' => 'my_courses#show', as: 'student_course'

  # health check used by Render
  get 'up' => 'rails/health#show', as: :rails_health_check
end
