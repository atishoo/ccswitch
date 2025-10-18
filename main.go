package main

import (
	"ccswitch/cmd"
)

// Version information (will be replaced during build)
var (
	version = "1.0.0"
	commit  = "unknown"
	date    = "unknown"
)

func init() {
	// Set version information to command package
	cmd.SetVersionInfo(version, commit, date)
}

func main() {
	cmd.Execute()
}