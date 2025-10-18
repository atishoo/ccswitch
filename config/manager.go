package config

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
)

// Manager configuration manager
type Manager struct {
	homeDir    string
	claudeDir  string
	configFile string
}

// NewManager creates configuration manager instance
func NewManager() (*Manager, error) {
	homeDir, err := os.UserHomeDir()
	if err != nil {
		return nil, fmt.Errorf("failed to get user home directory: %w", err)
	}

	claudeDir := filepath.Join(homeDir, ".claude")
	configFile := filepath.Join(claudeDir, "settings.json")

	return &Manager{
		homeDir:    homeDir,
		claudeDir:  claudeDir,
		configFile: configFile,
	}, nil
}

// Config configuration structure
type Config struct {
	Env map[string]string `json:"env"`
}

// ensureClaudeDir ensures Claude directory exists
func (m *Manager) ensureClaudeDir() error {
	if _, err := os.Stat(m.claudeDir); os.IsNotExist(err) {
		if err := os.MkdirAll(m.claudeDir, 0755); err != nil {
			return fmt.Errorf("failed to create Claude directory: %w", err)
		}
		fmt.Printf("✓ Created directory: %s\n", m.claudeDir)
	}
	return nil
}


// SwitchConfig switches configuration
func (m *Manager) SwitchConfig(configType string) error {
	// Ensure Claude directory exists
	if err := m.ensureClaudeDir(); err != nil {
		return err
	}

	// Source configuration file path
	sourceFile := filepath.Join(m.claudeDir, fmt.Sprintf("ccswitch-%s.tmp", configType))

	// Read configuration from external configuration file
	data, err := os.ReadFile(sourceFile)
	if err != nil {
		return fmt.Errorf("configuration file does not exist or is invalid: %v\n\nPlease run 'ccswitch %s init' to create configuration template, or manually create configuration file:\n  %s", err, configType, sourceFile)
	}

	// Write configuration file directly
	if err := os.WriteFile(m.configFile, data, 0644); err != nil {
		return fmt.Errorf("failed to write configuration file: %w", err)
	}

	fmt.Printf("✓ Switched to %s configuration\n", configType)
	fmt.Printf("✓ Configuration file: %s\n", m.configFile)
	return nil
}

// GetCurrentConfig gets current configuration
func (m *Manager) GetCurrentConfig() (*Config, error) {
	if _, err := os.Stat(m.configFile); os.IsNotExist(err) {
		return nil, fmt.Errorf("configuration file does not exist")
	}

	data, err := os.ReadFile(m.configFile)
	if err != nil {
		return nil, fmt.Errorf("failed to read configuration file: %w", err)
	}

	var config Config
	if err := json.Unmarshal(data, &config); err != nil {
		return nil, fmt.Errorf("failed to parse configuration file: %w", err)
	}

	return &config, nil
}

// ValidateConfig validates configuration file
func (m *Manager) ValidateConfig() error {
	config, err := m.GetCurrentConfig()
	if err != nil {
		return err
	}

	if len(config.Env) == 0 {
		return fmt.Errorf("env section in configuration file is empty")
	}

	fmt.Printf("✓ Configuration file validation passed, contains %d environment variables\n", len(config.Env))
	for key, value := range config.Env {
		fmt.Printf("  %s = %s\n", key, value)
	}

	return nil
}




// InitConfig initializes configuration template file
func (m *Manager) InitConfig(configType string) error {
	// Ensure directory exists
	if err := m.ensureClaudeDir(); err != nil {
		return err
	}

	configFile := filepath.Join(m.claudeDir, fmt.Sprintf("ccswitch-%s.tmp", configType))

	// Check if file already exists
	if _, err := os.Stat(configFile); err == nil {
		return fmt.Errorf("configuration file already exists: %s", configFile)
	}

	// Create empty configuration template
	emptyConfig := `{
  "env": {}
}`

	// Write configuration file
	if err := os.WriteFile(configFile, []byte(emptyConfig), 0644); err != nil {
		return fmt.Errorf("failed to create configuration file: %w", err)
	}

	fmt.Printf("✓ Created configuration template: %s\n", configFile)
	return nil
}

// GetConfigPath gets configuration file path
func (m *Manager) GetConfigPath() string {
	return m.configFile
}