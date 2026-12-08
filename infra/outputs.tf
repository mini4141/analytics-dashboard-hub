output "resource_group" {
  value = azurerm_resource_group.rg.name
}

output "acr_name" {
  value = azurerm_container_registry.acr.name
}

output "acr_login_server" {
  value = azurerm_container_registry.acr.login_server
}

output "web_url" {
  value = "https://${azurerm_container_app.web.ingress[0].fqdn}"
}

output "ingest_url" {
  value = "https://${azurerm_container_app.ingest.ingress[0].fqdn}"
}

output "storybook_url" {
  value = trimsuffix(azurerm_storage_account.st.primary_web_endpoint, "/")
}

output "storage_account" {
  value = azurerm_storage_account.st.name
}

output "app_insights" {
  value = azurerm_application_insights.ai.name
}
