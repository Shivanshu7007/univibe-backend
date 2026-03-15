class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("OTP_FROM_EMAIL", "UniVibe <shivanshu.mishra.work@gmail.com>")
  layout "mailer"
end
