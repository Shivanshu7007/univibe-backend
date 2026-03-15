module Api
  module V1
    class UniversitiesController < ApplicationController
      def index
        query = params[:q].to_s.strip
        universities = CampusCatalog.search(query:, limit: 20)

        render json: universities.map { |university|
          {
            id: university.slug,
            name: university.name,
            slug: university.slug,
            email_domain: nil,
            country_code: "IN",
            institution_type: university.institution_type,
            state_name: university.state_name,
            district_name: university.district_name,
            aishe_code: nil
          }
        }
      end
    end
  end
end
