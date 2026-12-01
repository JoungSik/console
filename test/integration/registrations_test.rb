require "test_helper"

class RegistrationsTest < ActionDispatch::IntegrationTest
  test "회원가입 경로는 제공하지 않는다" do
    get "/registration/new"
    assert_response :not_found

    assert_no_difference "User.count" do
      post "/registration", params: {
        user: {
          name: "신규사용자",
          email_address: "new@example.com",
          password: "password1",
          password_confirmation: "password1"
        },
        terms_agreed: "1",
        privacy_agreed: "1"
      }
    end
    assert_response :not_found
  end

  test "유효 토큰으로 이메일 인증하면 자동 로그인된다" do
    user = User.create!(
      name: "인증테스트",
      email_address: "verify@example.com",
      password: "password1",
      password_confirmation: "password1"
    )
    token = user.generate_token_for(:email_verification)

    get verify_registration_url(token: token)

    assert_redirected_to root_path
    user.reload
    assert user.email_verified?
  end

  test "이미 인증된 사용자가 인증 링크를 클릭하면 로그인 페이지로 안내된다" do
    user = users(:test_user)
    token = user.generate_token_for(:email_verification)

    get verify_registration_url(token: token)

    assert_redirected_to new_session_path
    assert_equal I18n.t("messages.success.email_already_verified"), flash[:notice]
  end

  test "만료/무효 토큰으로 인증하면 에러가 표시된다" do
    get verify_registration_url(token: "invalid_token")

    assert_redirected_to new_session_path
    assert_equal I18n.t("messages.errors.email_verification_link_invalid"), flash[:alert]
  end

  test "미인증 사용자가 로그인하면 차단되고 인증 이메일이 재발송된다" do
    user = User.create!(
      name: "미인증사용자",
      email_address: "unverified@example.com",
      password: "password1",
      password_confirmation: "password1"
    )

    assert_enqueued_emails 1 do
      post session_url, params: { email_address: "unverified@example.com", password: "password1" }
    end

    assert_redirected_to verify_pending_registration_path
  end

  test "verify_pending 페이지에 접근할 수 있다" do
    get verify_pending_registration_url
    assert_response :success
  end
end
