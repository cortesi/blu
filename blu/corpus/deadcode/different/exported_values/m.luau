export local used = 1
export local inside = 2
export local spare = 3
export function helper() return inside end
export function gone() return spare end
print(helper())
