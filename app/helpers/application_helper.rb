module ApplicationHelper
  def nav_link_to(name, path, active: current_page?(path))
    link_to name, path,
      class: [ "rounded-md px-2.5 sm:px-3 py-1.5", active ? "bg-gray-100 text-gray-900" : "text-gray-600 hover:text-gray-900" ],
      aria: { current: ("page" if active) }
  end
end
