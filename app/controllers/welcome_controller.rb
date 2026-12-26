# frozen_string_literal: true

# top page
class WelcomeController < ApplicationController
  skip_before_action :authenticate

  def index
    @event_search_form = EventSearchForm.new(event_search_form_params)
    @events = @event_search_form.search
    # @events = Event.page(params[:page]).per(3).
    #   where("start_at > ?", Time.zone.now).order(:start_at)
    # @events = Event.where("start_at >= ?", Time.zone.now).order(:start_at)
    # @events = Event.where("end_at >= ?", Time.zone.now).order(:start_at)
  end

  private

  def event_search_form_params
    # 想定外の型で届いた値は permit が取り除くので、未指定として扱われる
    permitted = params.permit(:page, event_search_form: %i[keyword start_at])
    (permitted[:event_search_form] || {}).merge(page: permitted[:page])
  end
end
