function ghdel
    if test (count $argv) -eq 0
        gh repo list --limit 100
        echo "Usage: ghdel OWNER/REPO"
        return 1
    end

    gh repo delete $argv[1]
end
