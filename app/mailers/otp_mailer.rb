class OtpMailer < ApplicationMailer
  def verification_code_email
    @code = params[:code]
    @expires_at = params[:expires_at]

    mail(to: params[:email], subject: "Your UniVibe verification code")
  end
end
