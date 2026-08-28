# frozen_string_literal: true

# Homebrew formula for yager.
class Yager < Formula
  desc "Rust/Ratatui terminal agent harness for chatting with local lab models"
  homepage "http://hrafngud.ravenmask.net:3300/nate/yager"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/yager.git",
      tag:      "v0.1.0",
      revision: "ad975735ebecc1af9d2c97d0aeb1ccb9a6b0acd0"
  license :cannot_represent

  depends_on "rust" => :build
  depends_on "ripgrep"

  def install
    forgejo_known_hosts = buildpath/"hrafngud_known_hosts"
    forgejo_known_hosts.write <<~EOS
      [hrafngud.ravenmask.net]:2222 ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC0+0Hbmp7uEAcyfBk8UoAm5srbke/uuFNi0KDlKaK2oZR91zt/EDy3rvti0JK3bnAvkOO4k4ySKs210j2eP/D83VAt2srR8+Mh3SbSb3qRQl4GjFw/6Wja+utvqVsdQk+tHbCffd6+8sj5ucvHozA/oFCAKCbJSfmsDqyi07nLMolweimpo2cxuBF+85+VaRoLVagcULCK9Vjlbw153UiPUR/kLh1d3FQ11wWM5BHvsg3qNpV4mqsHogtD2CqLcGyy7j0HX6DrzdITEi9YXouvuHT+8htlfjJy+xzlZekx1rmfI84tG9Ea+8/z1GxA2mlM7cFMuCnw9TpheSu2+05dq2KF6FKsFzG+MkNNTR4gaqV8T+vxkc83Orn3gj7lPuaftF8WU4JLb4EKpQUk2IPmHN4VzgTeX62cSj0BALeXJBw6k+93OJuq0pt0kSNDu2EYRxhQAtpm6qJ3JLZ4U1x8LKoqmYBfkPHOXXlqDN9DOdowp0NKyfWVnbfXA4sENhSm054vudh4WFUXH/25fX7tCyRHARETbM7gUhcf9VVhs6uPIhMFK0L7T8mMLOSNWBO9VH6W+6w/Izt11vO0xSEi/IsvgoMMy3XP6tmmiyqHkjI3+7BztVafc/vcQVjSPPK5QF89dyO6oLEDRuAigLs0qz310m37FAZ6pZfmuK1j8w==
    EOS

    ENV["CARGO_NET_GIT_FETCH_WITH_CLI"] = "true"
    ENV["SSH_AUTH_SOCK"] = "/Users/nate/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
    ENV["GIT_SSH_COMMAND"] = "ssh -F /dev/null -i /Users/nate/.ssh/id_ed25519 -o UserKnownHostsFile=#{forgejo_known_hosts} -o StrictHostKeyChecking=yes"

    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Terminal agent harness", shell_output("#{bin}/yager --help")
    assert_match "yager 0.1.0", shell_output("#{bin}/yager --version")
  end
end
