class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  layout "blank"

  def verify_pending
  end

  def verify
    user = User.find_by_token_for(:email_verification, params[:token])

    if user
      if user.email_verified?
        redirect_to new_session_path, notice: t("messages.success.email_already_verified")
      else
        user.update!(email_verified_at: Time.current)
        WelcomeMailer.welcome(user).deliver_later
        start_new_session_for user
        redirect_to root_path, notice: t("messages.success.registration_verify_email_sent")
      end
    else
      redirect_to new_session_path, alert: t("messages.errors.email_verification_link_invalid")
    end
  end
end
