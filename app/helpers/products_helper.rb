module ProductsHelper
  CERAKOTE_FINISHES = [
    { key: "original", name: "Original", image: "cerakote/original.jpg", thumb: "cerakote/thumbs/original-thumb.jpg" },
    { key: "olive-topo", name: "Olive Topo", image: "cerakote/olive-topo.jpg", thumb: "cerakote/thumbs/olive-topo-thumb.jpg" },
    { key: "gray-viper", name: "Gray Viper", image: "cerakote/gray-viper.jpg", thumb: "cerakote/thumbs/gray-viper-thumb.jpg" },
    { key: "topo-woodland", name: "Topo Woodland", image: "cerakote/topo-woodland.jpg", thumb: "cerakote/thumbs/topo-woodland-thumb.jpg" }
  ].freeze

  def cerakote_finishes
    CERAKOTE_FINISHES
  end
end
