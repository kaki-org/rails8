# frozen_string_literal: true

class EventSearchForm
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :keyword, :string
  attribute :page, :integer

  def search
    Event.search(
      keyword_for_search,
      where: { start_at: { gt: start_at } },
      page:,
      per_page: 10
    )
  end

  def start_at
    @start_at || Time.current
  end

  def start_at=(new_start_at)
    # JSON では数値や真偽値も届く
    @start_at = new_start_at.respond_to?(:in_time_zone) ? new_start_at.in_time_zone : nil
  rescue ArgumentError
    # 未ログインでも送れる値なので、日付として読めないときは未指定として扱う
    @start_at = nil
  end

  private

  def keyword_for_search
    keyword.presence || '*'
  end
end
