module DashboardHelper
  def stat_card(label, value, path)
    link_to path, class: "block bg-white rounded-xl border border-gray-200 p-4 hover:border-violet-300" do
      content_tag(:div, label, class: "text-sm text-gray-500") +
        content_tag(:div, value, class: "text-3xl font-semibold mt-2 text-gray-900")
    end
  end
end
