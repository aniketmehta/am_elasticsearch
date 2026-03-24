# == Define: elasticsearch::service::systemd
#
# This define manages the systemd-based Elasticsearch service for an instance.
#
# === Parameters
#
# [*ensure*]
#   String. Controls if the managed resources shall be <tt>present</tt> or
#   <tt>absent</tt>. Defaults to <tt>present</tt>.
#
# [*status*]
#   String to define the status of the service.
#   Defaults to <tt>enabled</tt>.
#
# [*service_ensure*]
#   Pre-resolved service ensure state (running/stopped/undef).
#
# [*service_enable*]
#   Pre-resolved service enable state (true/false).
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
define elasticsearch::service::systemd(
  String                    $ensure             = $elasticsearch::ensure,
  String                    $status             = $elasticsearch::status,
  Optional[Variant[String, Boolean]] $service_ensure = undef,
  Boolean                   $service_enable     = false,
  Optional[String]          $init_defaults_file = undef,
  Optional[Hash]            $init_defaults      = undef,
  Optional[String]          $init_template      = undef,
) {

  $notify_service = $elasticsearch::restart_on_change ? {
    true  => [ Exec["systemd_reload_${name}"], Service["elasticsearch-instance-${name}"] ],
    false => Exec["systemd_reload_${name}"]
  }

  if ( $status != 'unmanaged' and $ensure == 'present' ) {

    # defaults file content. Either from a hash or file
    if ($init_defaults_file != undef) {
      file { "${elasticsearch::defaults_location}/elasticsearch-${name}":
        ensure => $ensure,
        source => $init_defaults_file,
        owner  => 'root',
        group  => 'root',
        mode   => '0644',
        before => Service["elasticsearch-instance-${name}"],
        notify => $notify_service
      }

    } elsif ($init_defaults != undef and $init_defaults =~ Hash) {

      if('ES_USER' in $init_defaults) {
        if($init_defaults['ES_USER'] != $elasticsearch::elasticsearch_user) {
          fail('Found ES_USER setting for init_defaults but is not same as elasticsearch_user setting. Please use elasticsearch_user setting.')
        }
      }

      $init_defaults_pre_hash = { 'ES_USER' => $elasticsearch::elasticsearch_user, 'ES_GROUP' => $elasticsearch::elasticsearch_group, 'MAX_OPEN_FILES' => '65535' }
      $new_init_defaults = merge($init_defaults_pre_hash, $init_defaults)

      augeas { "defaults_${name}":
        incl    => "${elasticsearch::defaults_location}/elasticsearch-${name}",
        lens    => 'Shellvars.lns',
        changes => template("${module_name}/etc/sysconfig/defaults.erb"),
        before  => Service["elasticsearch-instance-${name}"],
        notify  => $notify_service
      }

    }

    # init file from template
    if ($init_template != undef) {

      $user  = $elasticsearch::elasticsearch_user
      $group = $elasticsearch::elasticsearch_group

      file { "/usr/lib/systemd/system/elasticsearch-${name}.service":
        ensure  => $ensure,
        content => template($init_template),
        before  => Service["elasticsearch-instance-${name}"],
        notify  => $notify_service
      }

    }

  $service_require = Exec["systemd_reload_${name}"]

  } elsif($status != 'unmanaged') {

    file { "/usr/lib/systemd/system/elasticsearch-${name}.service":
      ensure    => 'absent',
      subscribe => Service["elasticsearch-instance-${name}"],
      notify    => Exec["systemd_reload_${name}"]
    }

    file { "${elasticsearch::defaults_location}/elasticsearch-${name}":
      ensure    => 'absent',
      subscribe => Service["elasticsearch-instance-${name}"],
      notify    => Exec["systemd_reload_${name}"]
    }

    $service_require = undef

  }

  exec { "systemd_reload_${name}":
    command     => '/bin/systemctl daemon-reload',
    refreshonly => true,
  }

  if ($status != 'unmanaged') {

    # action
    service { "elasticsearch-instance-${name}":
      ensure     => $service_ensure,
      enable     => $service_enable,
      name       => "elasticsearch-${name}.service",
      hasstatus  => $elasticsearch::service_hasstatus,
      hasrestart => $elasticsearch::service_hasrestart,
      pattern    => $elasticsearch::service_pattern,
      provider   => 'systemd',
      require    => $service_require,
    }

  }

}
