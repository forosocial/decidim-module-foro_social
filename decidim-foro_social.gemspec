# frozen_string_literal: true

$LOAD_PATH.push File.expand_path("lib", __dir__)

require "decidim/foro_social/version"

Gem::Specification.new do |s|
  s.version = Decidim::ForoSocial::VERSION
  s.authors = ["Foro Social"]
  s.email = ["admin@forosocial.org"]
  s.license = "AGPL-3.0"
  s.homepage = "https://github.com/forosocial/decidim-module-foro_social"
  s.required_ruby_version = ">= 3.1"

  s.name = "decidim-foro_social"
  s.summary = "Customizaciones específicas de Foro Social para Decidim"
  s.description = "Añade el sistema de coordinadoras de revisión de enmiendas por taxonomía " \
                   "(Pactos/Conflictos/Propuestas), sustituyendo al autor original cuando hay " \
                   "una coordinadora asignada a la taxonomía de la propuesta."

  s.files = Dir[
    "{app,config,lib,db}/**/*",
    "LICENSE-AGPLv3.txt",
    "Rakefile",
    "README.md"
  ]

  s.require_paths = ["lib"]

  s.add_dependency "decidim-core", Decidim::ForoSocial::DECIDIM_VERSION
  s.add_dependency "decidim-proposals", Decidim::ForoSocial::DECIDIM_VERSION

  s.add_development_dependency "decidim-dev", Decidim::ForoSocial::DECIDIM_VERSION
end
