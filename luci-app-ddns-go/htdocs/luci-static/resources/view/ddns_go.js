'use strict';
'require view';
'require rpc';
'require ui';

var callServiceList = rpc.declare({
    object: 'service',
    method: 'list',
    params: ['name'],
    expect: { '': {} }
});

function serviceAction(name, action) {
    return rpc.declare({
        object: 'service',
        method: action,
        params: ['name'],
        expect: { result: true }
    })(name);
}

return view.extend({
    load: function() {
        return callServiceList('ddns-go').catch(function() { return {}; });
    },

    render: function(data) {
        var self = this;
        var container = E('div', { 'class': 'cbi-page' });
        container.appendChild(E('h2', { 'class': 'cbi-title' }, 'DDNS-GO 动态域名'));
        container.appendChild(E('p', { 'class': 'cbi-descr' }, '服务管理'));
        container.appendChild(E('div', { 'style': 'margin-bottom: 16px' },
            E('a', {
                'class': 'btn cbi-button cbi-button-action',
                'href': 'http://' + window.location.hostname + ':9876',
                'target': '_blank'
            }, '打开 Web 管理界面 (:9876)')
        ));

        var running = false;
        try {
            if (data && data['ddns-go'] && data['ddns-go'].instances) {
                running = Object.keys(data['ddns-go'].instances).length > 0;
            }
        } catch(e) {}

        container.appendChild(E('div', {
            'style': 'margin-bottom: 16px; padding: 12px 16px; border-radius: 6px; font-size: 14px; background: ' +
                (running ? '#f6ffed' : '#fff2e8') + '; border: 1px solid ' + (running ? '#b7eb8f' : '#ffbb96')
        }, E('span', { 'style': 'font-weight: bold; color: ' + (running ? '#52c41a' : '#fa541c') },
            running ? '\u25cf 运行中' : '\u25cb 已停止')));

        var ctrlDiv = E('div', { 'style': 'display: flex; gap: 8px; flex-wrap: wrap' });
        [['start', '\u542f\u52a8', 'action'], ['stop', '\u505c\u6b62', 'negative'], ['restart', '\u91cd\u542f', 'apply']].forEach(function(item) {
            ctrlDiv.appendChild(E('button', {
                'class': 'btn cbi-button cbi-button-' + item[2],
                'click': ui.createHandlerFn(self, function() {
                    return serviceAction('ddns-go', item[0]).then(function() {
                        ui.addNotification(null, E('p', {}, item[1] + ' \u6210\u529f'), 'info');
                        setTimeout(function() { window.location.reload(); }, 1000);
                    });
                })
            }, item[1]));
        });
        container.appendChild(ctrlDiv);
        return container;
    },
    handleSaveApply: null, handleSave: null, handleReset: null
});
