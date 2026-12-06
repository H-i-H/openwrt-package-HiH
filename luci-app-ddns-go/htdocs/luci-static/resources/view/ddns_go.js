'use strict';
'require view';
'require uci';
'require rpc';
'require ui';
'require form';

var callService = rpc.declare({
    object: 'service',
    method: 'start',
    params: ['name'],
    expect: { result: true }
});

return view.extend({
    load: function() {
        return uci.load('ddns-go');
    },

    render: function() {
        var self = this;
        var m, s, o;
        var container = E('div', { 'class': 'cbi-page' });

        container.appendChild(E('h2', { 'class': 'cbi-title' }, 'DDNS-GO 动态域名'));
        container.appendChild(E('p', { 'class': 'cbi-descr' }, '自动更新动态域名解析'));
        container.appendChild(E('div', { 'style': 'margin-bottom: 12px' },
            E('a', {
                'class': 'btn cbi-button cbi-button-action',
                'href': 'http://' + window.location.hostname + ':9876',
                'target': '_blank'
            }, '打开 Web 管理界面 (:9876)')
        ));

        var ctrlDiv = E('div', { 'style': 'margin-bottom: 16px; display: flex; gap: 8px; flex-wrap: wrap' });
        [['start', '启动', 'action'], ['stop', '停止', 'negative'], ['restart', '重启', 'apply']].forEach(function(item) {
            var action = item[0], label = item[1], cls = item[2];
            ctrlDiv.appendChild(E('button', {
                'class': 'btn cbi-button cbi-button-' + cls,
                'click': ui.createHandlerFn(self, function() {
                    return callService(action).then(function() {
                        ui.addNotification(null, E('p', {}, '已' + label + ' DDNS-GO 动态域名'), 'info');
                    }).catch(function(e) {
                        ui.addNotification(null, E('p', {}, '操作失败: ' + e), 'warning');
                    });
                })
            }, label));
        });
        container.appendChild(ctrlDiv);

        m = new form.Map('ddns-go', '基本设置', '修改后点击"保存 & 应用"生效');
        s = m.section(form.NamedSection, 'main', 'ddns_go');
        s.anonymous = false;
        s.addremove = false;
        o = s.option(form.Value, 'listen_port', 'Web 端口');
        o.datatype = 'port';
        o = s.option(form.Value, 'ipv6', '启用 IPv6');
        o.widget = 'select';
        o.value('0', '关闭');
        o.value('1', '开启');
        o = s.option(form.Value, 'log_level', '日志级别');
        o.widget = 'select';
        o.value('debug', 'debug');
        o.value('info', 'info');
        o.value('warn', 'warn');
        o.value('error', 'error');

        container.appendChild(m.render());
        return container;
    },

    handleSaveApply: function(ev, mode) {
        return this.handleSave(ev).then(function() {
            return callService('restart');
        }).then(function() {
            window.location.reload();
        });
    },
});
