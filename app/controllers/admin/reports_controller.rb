module Admin
  class ReportsController < BaseController
    before_action :require_full_admin!

    def index
      @reports = report_scope.order(created_at: :desc)
    end

    def show
      @report = report_scope.find(params[:id])
    end

    def edit
      @report = report_scope.find(params[:id])
    end

    def update
      @report = report_scope.find(params[:id])

      if @report.update(report_params)
        redirect_to admin_report_path(@report), notice: "Report updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @report = report_scope.find(params[:id])
      @report.destroy!
      redirect_to admin_reports_path, notice: "Report deleted."
    end

    private

    def report_scope
      Report.includes(:reporter, :reportable)
    end

    def report_params
      params.require(:report).permit(:reason, :status, :notes)
    end
  end
end
