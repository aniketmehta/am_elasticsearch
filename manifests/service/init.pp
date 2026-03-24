# == Define: elasticsearch::service::init
#
# This define manages the init-based Elasticsearch service for an instance.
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
define elasticsearch::service::init(
  String                    $ensure             = $elasticsearch::ensure,
  String                    $status             = $elasticsearch::status,
  Optional[Variant[String, Boolean]] $service_ensure = undef,
  Boolean                   $service_enable     = false,
  Optional[String]          $init_defaults_file = undef,
  Optional[Hash]            $init_defaults      = undef,
  Optional[String]          $init_template      = undef,
) {

  $notify_service = $elasticsearch::restart_on_change ? {
    true  => Service["elasticsearch-instance-${name}"],
    false => undef,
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

      file { "/etc/init.d/elasticsearch-${name}":
        ensure  => $ensure,
        content => template($init_template),
        owner   => 'root',
        group   => 'root',
        mode    => '0755',
        before  => Service["elasticsearch-instance-${name}"],
        notify  => $notify_service
      }

    }

  } elsif ($status != 'unmanaged') {

    file { "/etc/init.d/elasticsearch-${name}":
      ensure    => 'absent',
      subscribe => Service["elasticsearch-instance-${name}"]
    }

    file { "${elasticsearch::defaults_location}/elasticsearch-${name}":
      ensure    => 'absent',
      subscribe => Service["elasticsearch-${name}"]
    }

  }


  if ( $status != 'unmanaged') {

    # action
    service { "elasticsearch-instance-${name}":
      ensure     => $service_ensure,
      enable     => $service_enable,
      name       => "elasticsearch-${name}",
      hasstatus  => $elasticsearch::service_hasstatus,
      hasrestart => $elasticsearch::service_hasrestart,
      pattern    => $elasticsearch::service_pattern,
    }

  }

}
