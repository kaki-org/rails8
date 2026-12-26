# frozen_string_literal: true

class ApplicationController < ActionController::Base
  before_action :reset_stale_session
  before_action :authenticate
  helper_method :logged_in?, :current_user
  # rescue_from Exception, with: :error500
  # rescue_from ActiveRecord::RecordNotFound, ActionController::RoutingError, with: :error404

  def error404
    render 'error404', status: :not_found, formats: [:html]
  end

  def error500(e)
    logger.error [e, *e.backtrace].join("\n")
    render 'error500', status: :internal_server_error, formats: [:html]
  end

  private

  def logged_in?
    current_user.present?
  end

  def current_user
    return unless session[:user_id]

    @current_user ||= User.find_by(id: session[:user_id])
  end

  # 別の端末で退会したユーザのセッションが残っていたら、未ログインの状態に戻す
  def reset_stale_session
    reset_session if session[:user_id] && current_user.nil?
  end

  def authenticate
    return if logged_in?

    redirect_to root_path, alert: 'ログインしてください'
  end
end
