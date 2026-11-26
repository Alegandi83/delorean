resource "databricks_app" "this" {
  
  depends_on  = [ databricks_sql_endpoint.sql_dwh ]
  name        = "fungo-data-app"
  description = "Data App to deploy your content"

  resources = [{
    name = "sql-warehouse"
    sql_warehouse = {
      id         = databricks_sql_endpoint.sql_dwh.id
      permission = "CAN_MANAGE"
    }
    },
    {
      name = "serving-endpoint"
      serving_endpoint = {
        name       = "databricks-claude-sonnet-5-5"
        permission = "CAN_QUERY"
      }
    }]
}