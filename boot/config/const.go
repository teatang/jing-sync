package config

// AppVersion 应用版本号（可通过 -ldflags "-X jing-sync/boot/config.AppVersion=..." 在构建时覆盖）
var AppVersion = "1.3.1"

type EnvType string

const (
	EnvTypeProd EnvType = "prod"
	EnvTypeDev EnvType = "dev"
	EnvTypeTest	EnvType = "test"
	EnvTypeUnitTest EnvType = "unit_test"
)

// error type
type ErrType uint32

const (
	ErrTypeTimeout ErrType = iota
)

var ErrTypeName = map[ErrType]string{
	ErrTypeTimeout: "timeout",
}

var ErrTypeMsg = map[ErrType]string{
	ErrTypeTimeout: "请求超时",
}
