module GraphScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_graph
  end

  private
    def set_graph
      @graph = Current.user.graphs.find(params[:graph_id])
    end
end
