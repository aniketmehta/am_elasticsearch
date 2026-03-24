# == Define: elasticsearch::service
#
# This define exists to coordinate all service management related actions,
# functionality and logical units in a central place.
#
# It resolves the service ensure/enable state from the ensure and status
# parameters and delegates to the appropriate provider-specific define.
#
# === Parameters
#
# [*ensure*]
#   String. Controls if the managed resources shall be <tt>present</tt> or
#   <tt>absent</tt>.
#   Defaults to <tt>present</tt>.
#
# [*status*]
#   String to define the status of the service. Possible values:
#   <tt>enabled</tt>, <tt>disabled</tt>, <tt>running</tt>, <tt>unmanaged</tt>.
#   Defaults to <tt>enabled</tt>.
#
# [*init_defaults*]
#   Defaults file content in hash representation
#
# [*init_defaults_file*]
#   Defaults file as puppet resource
#
# [*init_template*]
#   Service file as a template
#
# === Authors
#
# * Richard Pijnenburg <mailto:richard.pijnenburg@elasticsearch.com>
#
define elasticsearch::service(
  String                    $ensure             = $elasticsearch::ensure,
  String                    $status             = $elasticsearch::status,
  Optional[String]          $init_defaults_file = undef,
  Optional[Hash]            $init_defaults      = undef,
  Optional[String]          $init_template      = undef,
) {

  # Resolve service ensure and enable from status
  if $ensure == 'present' {
    case $status {
      'enabled': {
        $service_ensure = 'running'
        $service_enable = true
      }
      'disabled': {
        $service_ensure = 'stopped'
        $service_enable = false
      }
      'running': {
        $service_ensure = 'running'
        $service_enable = false
      }
      'unmanaged': {
        $service_ensure = undef
        $service_enable = false
      }
      default: {
        fail("\"${status}\" is an unknown service status value")
      }
    }
  } else {
    $service_ensure = 'stopped'
    $service_enable = false
  }

  case $elasticsearch::real_service_provider {

    'init': {
      elasticsearch::service::init { $name:
        ensure             => $ensure,
        status             => $status,
        service_ensure     => $service_ensure,
        service_enable     => $service_enable,
        init_defaults_file => $init_defaults_file,
        init_defaults      => $init_defaults,
        init_template      => $init_template,
      }
    }
    'systemd': {
      elasticsearch::service::systemd { $name:
        ensure             => $ensure,
        status             => $status,
        service_ensure     => $service_ensure,
        service_enable     => $service_enable,
        init_defaults_file => $init_defaults_file,
        init_defaults      => $init_defaults,
        init_template      => $init_template,
      }
    }
    default: {
      fail("Unknown service provider ${elasticsearch::real_service_provider}")
    }

  }

}
