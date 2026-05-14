export type System = {
	priority: number?,
	depends_on: { string }?,
	boot: (() -> ())?,
}

return {}
