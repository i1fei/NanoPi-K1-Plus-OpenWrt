'use strict';
'require view';
'require form';
return view.extend({render:function(){var m=new form.Map('k1ap','板载 Wi-Fi','保存并应用会短暂断开无线，不重启有线网络。密码留空使用本机首启密码（/etc/k1-ap.key）。');var s=m.section(form.NamedSection,'ap','ap');s.addremove=false;var o=s.option(form.Flag,'enabled','启用热点');o.rmempty=false;o=s.option(form.Value,'ssid','热点名称');o.rmempty=false;o.datatype='maxlength(32)';o=s.option(form.ListValue,'channel','2.4 GHz 信道');for(var i=1;i<=13;i++)o.value(String(i));o=s.option(form.Value,'key','WPA2 密码');o.password=true;o.datatype='and(minlength(8),maxlength(63))';o.rmempty=true;return m.render();}});
