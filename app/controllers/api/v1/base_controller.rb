module Api
  module V1
    class BaseController < ApplicationController
      before_action :authenticate_user!

      private

      def authenticate_user!
        token = request.headers["Authorization"].to_s.remove("Bearer ").presence
        payload = token.present? ? JsonWebToken.decode(token) : nil
        Current.user = payload.present? ? User.find_by(id: payload[:user_id]) : nil

        return render json: { error: "Unauthorized" }, status: :unauthorized unless Current.user
        return render json: { error: "Account is deactivated", code: "account_deactivated" }, status: :forbidden if Current.user.deactivated?
      end

      def current_user
        Current.user
      end

      def render_error(message, status: :unprocessable_entity, details: {})
        render json: { error: message, details: }, status:
      end

      def render_auth_payload(user)
        render json: {
          token: JsonWebToken.encode({ user_id: user.id }),
          user: user_payload(user)
        }
      end

      def user_payload(user)
        profile_image_url = user.profile_image.attached? ? rails_blob_url(user.profile_image, only_path: false) : user.avatar_url

        {
          id: user.id,
          email: user.email,
          full_name: user.full_name,
          age: user.age,
          date_of_birth: user.date_of_birth,
          major: user.major,
          degree_name: user.degree_name,
          academic_year: user.academic_year,
          semester: user.semester,
          bio: user.bio,
          avatar_url: profile_image_url,
          photo_urls: profile_image_url.present? ? [profile_image_url] : user.photo_urls,
          interests: user.interests,
          verification_status: user.verification_status,
          account_status: user.account_status,
          onboarding_completed: user.onboarding_completed,
          trust_score: user.trust_score,
          prefer_same_degree: user.prefer_same_degree,
          prefer_same_year: user.prefer_same_year,
          prefer_same_semester: user.prefer_same_semester,
          show_active_status: user.show_active_status,
          show_me_on_campus: user.show_me_on_campus,
          university: {
            id: user.university.id,
            name: user.university.name,
            slug: user.university.slug,
            email_domain: user.university.email_domain
          }
        }
      end

      def match_payload(match, viewer: current_user)
        other_user = match.other_user(viewer)

        {
          id: match.id,
          status: match.status,
          matched_at: match.matched_at,
          conversation_id: match.conversation&.id,
          user: user_payload(other_user)
        }
      end

      def pending_like_payload(swipe)
        liker = swipe.actor
        preview_image_url =
          if liker.profile_image.attached?
            rails_blob_url(liker.profile_image, only_path: false)
          else
            liker.avatar_url.presence || liker.photo_urls.first
          end

        {
          id: swipe.id,
          liker_id: liker.id,
          liked_at: swipe.created_at,
          preview_image_url:
        }
      end

      def conversation_payload(conversation, viewer: current_user)
        other_user = conversation.match.other_user(viewer)
        last_message = conversation.messages.order(created_at: :desc).first
        unread_count = conversation.messages.where.not(sender_id: viewer.id).where(read_at: nil).count

        {
          id: conversation.id,
          match_id: conversation.match_id,
          other_user: user_payload(other_user),
          last_message_at: conversation.last_message_at,
          last_message: last_message ? message_payload(last_message) : nil,
          unread_count:
        }
      end

      def message_payload(message)
        {
          id: message.id,
          conversation_id: message.conversation_id,
          sender_id: message.sender_id,
          body: message.body,
          read_at: message.read_at,
          created_at: message.created_at
        }
      end

      def campus_post_payload(post)
        {
          id: post.id,
          body: post.body,
          tag: post.tag,
          likes_count: post.likes_count,
          comments_count: post.comments_count,
          published_at: post.published_at,
          liked_by_me: current_user.present? ? post.likes.exists?(user_id: current_user.id) : false,
          image_url: post.image.attached? ? rails_blob_url(post.image, only_path: false) : nil,
          user: user_payload(post.user)
        }
      end

      def campus_post_like_payload(like)
        {
          id: like.id,
          user: user_payload(like.user),
          created_at: like.created_at
        }
      end

      def campus_post_comment_payload(comment)
        {
          id: comment.id,
          body: comment.body,
          created_at: comment.created_at,
          user: user_payload(comment.user),
          replies: comment.replies.includes(:user, replies: :user).order(created_at: :asc).map { |reply| campus_post_comment_payload(reply) }
        }
      end

      def campus_event_payload(event)
        {
          id: event.id,
          title: event.title,
          description: event.description,
          category: event.category,
          sub_category: event.sub_category,
          location: event.location,
          starts_at: event.starts_at,
          ends_at: event.ends_at,
          attendees_count: event.attendees_count,
          university: {
            id: event.university.id,
            name: event.university.name,
            slug: event.university.slug,
            email_domain: event.university.email_domain
          },
          creator: event.creator ? user_payload(event.creator) : nil
        }
      end

      def student_id_verification_payload(verification)
        {
          id: verification.id,
          status: verification.status,
          id_card_source: verification.id_card_source,
          document_side: verification.document_side,
          student_name: verification.student_name,
          date_of_birth: verification.date_of_birth,
          college_name: verification.college_name,
          course_name: verification.course_name,
          program_enrolled: verification.program_enrolled,
          enrollment_number: verification.enrollment_number,
          academic_year_label: verification.academic_year_label,
          campus_name: verification.campus_name,
          ocr_confidence: verification.ocr_confidence,
          fraud_score: verification.fraud_score,
          auto_flags_count: verification.auto_flags_count,
          manual_review_required: verification.manual_review_required,
          fraud_signals: verification.fraud_signals,
          extracted_fields: verification.extracted_fields,
          review_notes: verification.review_notes,
          submitted_at: verification.submitted_at,
          reviewed_at: verification.reviewed_at,
          id_card_image_url: verification.id_card_image.attached? ? rails_blob_url(verification.id_card_image, only_path: false) : nil
        }
      end

      def student_id_preview_payload(preview)
        {
          student_name: preview[:fields][:student_name],
          date_of_birth: preview[:fields][:date_of_birth],
          college_name: preview[:fields][:college_name],
          course_name: preview[:fields][:course_name],
          program_enrolled: preview[:fields][:program_enrolled],
          enrollment_number: preview[:fields][:enrollment_number],
          academic_year_label: preview[:fields][:academic_year_label],
          campus_name: preview[:fields][:campus_name],
          ocr_confidence: preview[:confidence],
          extracted_fields: preview[:metadata].merge(preview[:fields])
        }
      end
    end
  end
end
