# O output do módulo raiz pode expor um output do módulo filho.

output "id_do_security_group_criado_pelo_modulo" {
  description = "Mostra o ID do SG que foi criado dentro do módulo."
  # A sintaxe para acessar o output de um módulo é: module.<NOME_DA_CHAMADA>.<NOME_DO_OUTPUT>
  value = module.sg_web.security_group_id
}
