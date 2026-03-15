class EventAttendance < ApplicationRecord
  belongs_to :campus_event
  belongs_to :user

  enum :status, { going: "going", interested: "interested", declined: "declined" }, validate: true

  validates :user_id, uniqueness: { scope: :campus_event_id }

  after_commit :refresh_attendee_count

  private

  def refresh_attendee_count
    campus_event.update_column(:attendees_count, campus_event.event_attendances.going.count)
  end
end
