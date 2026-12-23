local operator = require("app/operator")
export type Kind = operator.Kind
export type Plan = { kind: Kind }
export type Analysis = { plan: Plan, id: string }
return {}
