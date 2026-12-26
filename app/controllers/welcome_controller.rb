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
    # 想定外の型で届いた値は未指定として扱う（配列は permit を通っても残るため、型を確かめる）
    permitted = params.permit(:page, event_search_form: %i[keyword start_at])
    conditions = permitted[:event_search_form]
    conditions = {} unless conditions.is_a?(ActionController::Parameters)
    conditions.merge(page: permitted[:page])
  end
end
