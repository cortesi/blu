export local limit = 10
export local name, size = "a", limit + 1
export function area(w) return w * limit end
print(limit, area(size))
name = "b"
