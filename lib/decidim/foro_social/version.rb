# frozen_string_literal: true

module Decidim
  module ForoSocial
    VERSION = "0.1.0"
    # Fijado a la misma versión de Decidim que usa la app principal (Gemfile).
    # Súbelo a la vez que subas la versión de Decidim en la app anfitriona:
    # los overrides de este gem están escritos contra el código exacto de
    # esa versión (0.31.4) y pueden romper en silencio con una versión
    # distinta si no se revisan primero (por eso el guard de checksums MD5
    # en spec/lib/overrides_spec.rb).
    DECIDIM_VERSION = "0.31.4"
  end
end
