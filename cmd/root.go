package cmd

import (
	"fmt"
	"os"

	"ccswitch/config"

	"github.com/spf13/cobra"
)

var (
	version = "1.0.0"
	commit  = "unknown"
	date    = "unknown"
	verbose bool
	quiet   bool
)

// rootCmd represents the base command when called without any subcommands
var rootCmd = &cobra.Command{
	Use:   "ccswitch",
	Short: "Claude configuration switching tool",
	Long: `ccswitch is a command-line tool for quickly switching Claude configuration files.

Supports dynamic configuration switching, users can create configuration environments
with any name, and provides friendly error handling and operation feedback.

Examples:
  ccswitch cc          # Switch to CC configuration (proxy)
  ccswitch glm         # Switch to GLM configuration (ZhipuAI)
  ccswitch cc init     # Initialize CC configuration template
  ccswitch glm init    # Initialize GLM configuration template
  ccswitch show        # Display current configuration`,
	Version: fmt.Sprintf("%s (commit: %s, built: %s)", version, commit, date),
	Run: func(cmd *cobra.Command, args []string) {
		// Handle dynamic parameters
		if len(args) == 0 {
			// Show detailed usage instructions when no parameters
			showUsageInfo()
			return
		}

		configName := args[0]

		// Check if it's an init command
		if len(args) == 2 && args[1] == "init" {
			initConfig(configName)
			return
		}

		// Switch configuration
		switchConfig(configName)
	},
	Args: cobra.MaximumNArgs(2),
}


// showCmd displays current configuration
var showCmd = &cobra.Command{
	Use:   "show",
	Short: "Display current configuration",
	Long:  `Display the content of the current Claude configuration file.`,
	Run: func(cmd *cobra.Command, args []string) {
		manager, err := config.NewManager()
		if err != nil {
			printError(fmt.Sprintf("❌ Failed to initialize configuration manager: %v", err))
			os.Exit(1)
		}

		printOutput(fmt.Sprintf("Configuration file path: %s", manager.GetConfigPath()))
		printVerbose("Reading current configuration...")

		config, err := manager.GetCurrentConfig()
		if err != nil {
			printError(fmt.Sprintf("❌ Failed to read configuration: %v", err))
			os.Exit(1)
		}

		if !quiet {
			fmt.Println("\nCurrent configuration:")
			fmt.Println("----------")
			for key, value := range config.Env {
				fmt.Printf("%s = %s\n", key, value)
			}
			fmt.Println("----------")
		}
		printVerbose(fmt.Sprintf("Found %d configuration entries", len(config.Env)))
	},
}

// checkCmd validates configuration file
var checkCmd = &cobra.Command{
	Use:   "check",
	Short: "Validate configuration file",
	Long:  `Validate whether the format and content of the current configuration file are correct.`,
	Run: func(cmd *cobra.Command, args []string) {
		printVerbose("Initializing configuration manager...")
		manager, err := config.NewManager()
		if err != nil {
			printError(fmt.Sprintf("❌ Failed to initialize configuration manager: %v", err))
			os.Exit(1)
		}

		printVerbose("Validating configuration file...")
		if err := manager.ValidateConfig(); err != nil {
			printError(fmt.Sprintf("❌ Configuration validation failed: %v", err))
			os.Exit(1)
		}

		printOutput("✅ Configuration file validation passed!")
	},
}

// pathCmd displays configuration file path
var pathCmd = &cobra.Command{
	Use:   "path",
	Short: "Display configuration file path",
	Long:  `Display the full path to the Claude configuration file.`,
	Run: func(cmd *cobra.Command, args []string) {
		printVerbose("Initializing configuration manager...")
		manager, err := config.NewManager()
		if err != nil {
			printError(fmt.Sprintf("❌ Failed to initialize configuration manager: %v", err))
			os.Exit(1)
		}

		printOutput(manager.GetConfigPath())
	},
}

// SetVersionInfo sets version information
func SetVersionInfo(v, c, d string) {
	version = v
	commit = c
	date = d
}

// printOutput handles output based on verbose and quiet flags
func printOutput(message string) {
	if !quiet {
		fmt.Println(message)
	}
}

// printVerbose handles verbose output
func printVerbose(message string) {
	if verbose && !quiet {
		fmt.Println(message)
	}
}

// printError handles error output (always shown)
func printError(message string) {
	fmt.Fprintf(os.Stderr, "%s\n", message)
}

// Execute executes the root command
func Execute() {
	if err := rootCmd.Execute(); err != nil {
		fmt.Fprintf(os.Stderr, "❌ Failed to execute command: %v\n", err)
		os.Exit(1)
	}
}

// showUsageInfo displays detailed usage instructions
func showUsageInfo() {
	fmt.Println("🔧 CCswitch - Claude Configuration Switching Tool")
	fmt.Println()

	fmt.Println("📋 Usage:")
	fmt.Println("  ccswitch <config_name>        # Switch to specified configuration")
	fmt.Println("  ccswitch <config_name> init   # Initialize configuration template")
	fmt.Println("  ccswitch show                 # Display current configuration")
	fmt.Println("  ccswitch check                # Validate configuration file")
	fmt.Println("  ccswitch path                 # Display configuration file path")
	fmt.Println()

	fmt.Println("🎯 Configuration Examples:")
	fmt.Println("  ccswitch cc                   # Switch to CC configuration (proxy)")
	fmt.Println("  ccswitch glm                  # Switch to GLM configuration (ZhipuAI)")
	fmt.Println("  ccswitch cc init              # Initialize CC configuration template")
	fmt.Println("  ccswitch glm init             # Initialize GLM configuration template")
	fmt.Println("  ccswitch myenv init           # Initialize custom configuration template")
	fmt.Println()

	fmt.Println("📁 Configuration File Structure:")
	fmt.Println("  ~/.claude/")
	fmt.Println("  ├── settings.json                    # Main configuration file")
	fmt.Println("  ├── ccswitch-cc.tmp                # CC configuration template")
	fmt.Println("  ├── ccswitch-glm.tmp               # GLM configuration template")
	fmt.Println("  └── ccswitch-<config_name>.tmp     # Custom configuration template")
	fmt.Println()

	fmt.Println("✨ Features:")
	fmt.Println("  ✓ Support for arbitrary configuration names")
	fmt.Println("  ✓ Pure external configuration driven")
	fmt.Println("  ✓ Configuration file validation and error handling")
	fmt.Println("  ✓ Clean without backups")
	fmt.Println()

	fmt.Println("💡 Tips:")
	fmt.Println("  • Configuration file format: {\"env\": {\"KEY\": \"value\"}}")
	fmt.Println("  • Use init to create empty configuration templates, then edit manually")
	fmt.Println("  • Directly overwrite main configuration file, no backups created")
	fmt.Println("  • Configuration file creation method will be prompted when file doesn't exist")
	fmt.Println()

	fmt.Println("📖 More Help:")
	fmt.Println("  ccswitch --help    # Display complete help information")
}

// initConfig initializes configuration template
func initConfig(configName string) {
	printVerbose(fmt.Sprintf("Initializing configuration manager for %s...", configName))
	manager, err := config.NewManager()
	if err != nil {
		printError(fmt.Sprintf("❌ Failed to initialize configuration manager: %v", err))
		os.Exit(1)
	}

	printVerbose(fmt.Sprintf("Creating configuration template for %s...", configName))
	if err := manager.InitConfig(configName); err != nil {
		printError(fmt.Sprintf("❌ Failed to initialize configuration: %v", err))
		os.Exit(1)
	}

	printOutput(fmt.Sprintf("🎉 Successfully created %s configuration template!", configName))
	printOutput(fmt.Sprintf("💡 You can now edit the configuration file: ~/.claude/ccswitch-%s.tmp", configName))
}

// switchConfig switches configuration
func switchConfig(configName string) {
	printVerbose(fmt.Sprintf("Initializing configuration manager for %s...", configName))
	manager, err := config.NewManager()
	if err != nil {
		printError(fmt.Sprintf("❌ Failed to initialize configuration manager: %v", err))
		os.Exit(1)
	}

	printVerbose(fmt.Sprintf("Switching to %s configuration...", configName))
	if err := manager.SwitchConfig(configName); err != nil {
		printError(fmt.Sprintf("❌ Failed to switch configuration: %v", err))
		os.Exit(1)
	}

	printOutput(fmt.Sprintf("🎉 Successfully switched to %s configuration!", configName))
}

func init() {
	// Add subcommands
	rootCmd.AddCommand(showCmd)
	rootCmd.AddCommand(checkCmd)
	rootCmd.AddCommand(pathCmd)

	// Set global flags
	rootCmd.PersistentFlags().BoolVarP(&verbose, "verbose", "v", false, "Verbose output")
	rootCmd.PersistentFlags().BoolVarP(&quiet, "quiet", "q", false, "Quiet mode")

	// Add version flag
	rootCmd.SetVersionTemplate("{{.Version}}\n")
}