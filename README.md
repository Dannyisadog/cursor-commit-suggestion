# cursor-commit

A smart shell script that uses Cursor's AI agent to generate commit messages and lets you choose the best one.

## ⚡ Quick Start

Install globally and start using it right away:

```bash
git clone <your-repo-url>
cd cursor-commit
chmod +x cursor-commit.sh
sudo ln -s "$(pwd)/cursor-commit.sh" /usr/local/bin/cursor-commit
```

Then from any git repository:

```bash
cursor-commit
```

## 🚀 Features

- 🤖 **AI-Powered**: Uses `cursor-agent` to generate intelligent commit messages
- 🎯 **Multiple Options**: Generates 3 different commit message suggestions
- 🎨 **Interactive**: Simple, colorful CLI interface for easy selection
- ⚡ **Automatic Staging**: Auto-stages changes if nothing is staged
- ✅ **Safety Checks**: Validates git repository and changes before committing
- 🎨 **Beautiful Output**: Color-coded messages for better readability

## 📋 Prerequisites

- **Git**: Must be in a git repository
- **cursor-agent**: Cursor's AI agent CLI tool must be installed and accessible in your PATH
- **Bash**: Compatible with bash 3.2+ (works on macOS default bash)

## 🔧 Installation

### Option 1: Global Installation (Recommended)

Install as a global command accessible from anywhere:

```bash
# Clone or download this repository
git clone <your-repo-url>
cd cursor-commit

# Make the script executable
chmod +x cursor-commit.sh

# Create a symlink in /usr/local/bin (requires sudo)
sudo ln -s "$(pwd)/cursor-commit.sh" /usr/local/bin/cursor-commit

# Verify installation
which cursor-commit
```

Now you can run `cursor-commit` from any git repository!

### Option 2: Local Installation

If you prefer to keep it local and add to PATH:

```bash
# Clone or download this repository
git clone <your-repo-url>
cd cursor-commit

# Make the script executable
chmod +x cursor-commit.sh

# Add to your PATH in ~/.zshrc or ~/.bashrc
echo 'export PATH="$PATH:'"$(pwd)"'"' >> ~/.zshrc

# Reload your shell
source ~/.zshrc
```

## 📖 Usage

### Basic Usage

Simply run the command in any git repository with changes:

```bash
cursor-commit
```

Or if you installed locally without global setup:

```bash
./cursor-commit.sh
```

### Step-by-Step Flow

1. **Check Repository**: Script verifies you're in a git repository
2. **Check Changes**: Verifies there are changes to commit
3. **Auto-Stage**: Stages all changes if nothing is staged yet
4. **Generate Messages**: Calls cursor-agent to generate 3 commit messages
5. **Choose**: Displays the 3 options and prompts you to select [1-3]
6. **Commit**: Creates a commit with your selected message

### Example Session

```bash
$ cursor-commit

🔍 Checking git repository status...
📦 No staged changes found. Staging all changes...
✓ Changes staged

🤖 Generating commit messages with cursor-agent...

📝 Generated commit message options:

[1] feat: add cursor-agent integration for automated commit messages

[2] Add shell script for interactive commit message generation

[3] Implement AI-powered commit message selector with cursor-agent

Please select a commit message [1-3]: 2

✓ Selected message: Add shell script for interactive commit message generation

💾 Committing changes...

✅ Successfully committed!

a1b2c3d Add shell script for interactive commit message generation
```

## 🎨 Output Colors

- 🔵 **Blue**: Informational messages
- 🟢 **Green**: Success messages
- 🟡 **Yellow**: Warnings
- 🔴 **Red**: Errors

## 🗑️ Uninstallation

If you installed globally:

```bash
# Remove the symlink
sudo rm /usr/local/bin/cursor-commit
```

If you added to PATH, remove the export line from your `~/.zshrc` or `~/.bashrc`.

## ⚙️ Configuration

The script uses default `cursor-agent` settings. If your cursor-agent has different command syntax, you may need to modify line 42:

```bash
COMMIT_MESSAGES=$(cursor-agent commit-message --count 3 2>/dev/null || {
```

## 🐛 Troubleshooting

### "cursor-agent is not available or failed"

Make sure cursor-agent is installed and accessible:
```bash
which cursor-agent
cursor-agent --version
```

### "Not a git repository"

Run the command from within a git repository:
```bash
cd /path/to/your/git/repo
cursor-commit
```

### "No changes to commit"

Make sure you have uncommitted changes:
```bash
git status
```

## 🤝 Contributing

Feel free to submit issues or pull requests to improve this tool!

## 📄 License

MIT License - feel free to use and modify as needed.

## 💡 Tips

- The script automatically stages all changes if nothing is staged
- You can press Ctrl+C at any time to cancel
- Invalid selections (not 1-3) will exit safely without committing
- The script preserves your changes if anything goes wrong

## 🔗 Related

- [Cursor](https://cursor.sh) - AI-powered code editor
- [cursor-agent](https://cursor.sh/docs) - Cursor's CLI agent tool

