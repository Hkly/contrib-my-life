module ApplicationHelper
  def nav_link_to(name, path, active: current_page?(path))
    link_to name, path,
      class: [ "rounded-md px-2.5 sm:px-3 py-1.5", active ? "bg-gray-100 text-gray-900 dark:bg-gray-800 dark:text-gray-100" : "text-gray-600 hover:text-gray-900 dark:text-gray-400 dark:hover:text-gray-100" ],
      aria: { current: ("page" if active) }
  end

  def back_link_to(label, path)
    link_to "← #{label}", path, class: "text-sm text-gray-600 dark:text-gray-400 hover:text-gray-900 dark:hover:text-gray-100"
  end

  # A quiet plus-icon button; the label is kept for screen readers and the hover tooltip.
  def add_link_to(label, path)
    link_to path, title: label, aria: { label: label },
      class: "inline-flex items-center justify-center rounded-lg border border-gray-300 p-1.5 text-gray-600 hover:bg-gray-100 hover:text-gray-900 dark:border-gray-700 dark:text-gray-400 dark:hover:bg-gray-800 dark:hover:text-gray-100" do
      tag.svg(xmlns: "http://www.w3.org/2000/svg", viewBox: "0 0 20 20", fill: "currentColor", class: "size-5", aria: { hidden: true }) do
        tag.path(d: "M10.75 4.75a.75.75 0 0 0-1.5 0v4.5h-4.5a.75.75 0 0 0 0 1.5h4.5v4.5a.75.75 0 0 0 1.5 0v-4.5h4.5a.75.75 0 0 0 0-1.5h-4.5v-4.5Z")
      end
    end
  end

  def current_theme
    authenticated? ? Current.user.theme : "system"
  end
end
