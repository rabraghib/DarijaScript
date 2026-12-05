//go:build !js

package entrypoint

import "github.com/rabraghib/darijascript/v2/cmd"

func Entrypoint() {
	cmd.Execute()
}
