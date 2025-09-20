local process = require("@lune/process")

print("Updating packages...")
process.exec("wally", {
	"install",
})
print("Packages updated.")

print("Updating sourcemap...")
process.exec("rojo", {
	"sourcemap",
	"-o",
	"sourcemap.json",
})
print("Sourcemap updated.")

print("Typing packages...")
process.exec("wally-package-types", {
	"--sourcemap",
	"sourcemap.json",
	"Packages",
})
process.exec("wally-package-types", {
	"--sourcemap",
	"sourcemap.json",
	"ServerPackages",
})
print("Packages typed.")

print("Updating sourcemap again...")
process.exec("rojo", {
	"sourcemap",
	"-o",
	"sourcemap.json",
})
print("Sourcemap updated.")

print("Update complete!")
