document.addEventListener('DOMContentLoaded',()=>{
 const toggle=document.querySelector('.menu-toggle'),nav=document.querySelector('.main-nav');
 if(toggle&&nav) toggle.addEventListener('click',()=>{const open=nav.classList.toggle('open');toggle.setAttribute('aria-expanded',open?'true':'false');});
 document.querySelectorAll('[data-confirm]').forEach(el=>el.addEventListener('click',e=>{if(!confirm(el.dataset.confirm||'Confirmar acao?'))e.preventDefault();}));
 const chatForm=document.querySelector('#chat-form'),chatInput=document.querySelector('#chat-input'),messages=document.querySelector('#chat-messages');
 const replies=[
  [/pre[cç]o|valor|quanto/i,'Os valores de referencia estao na pagina de Servicos e os pacotes na pagina de Combos. O valor final pode variar conforme o porte e o estado do veiculo.'],
  [/agend|hor[aá]rio|marcar/i,'Vamos reservar seu atendimento! Use o botao Agendar no menu para informar seus dados, veiculo, servicos e melhor horario.'],
  [/promo|desconto/i,'As ofertas vigentes ficam na pagina Promocoes. Confira a validade e os dias de cada campanha antes de solicitar o atendimento.'],
  [/hist[oó]rico|placa/i,'Na pagina Historico, informe a placa do veiculo para consultar os atendimentos registrados no sistema.'],
  [/lavagem|polimento|vitrifica|higien/i,'Temos lavagem tecnica, higienizacao interna, polimento, vitrificacao, revitalizacao de farois e outros cuidados. Consulte a pagina Servicos.'],
  [/contato|whats|telefone/i,'No momento, este prototipo nao possui telefone comercial configurado. O formulario de agendamento registra sua solicitacao diretamente no sistema.']
 ];
 function addBubble(text,kind){const b=document.createElement('div');b.className='bubble '+(kind||'');b.textContent=text;messages.appendChild(b);messages.scrollTop=messages.scrollHeight;}
 function answer(text){const item=replies.find(r=>r[0].test(text));return item?item[1]:'Posso ajudar com agendamentos, valores, servicos, combos, promocoes e historico por placa. Escolha um atalho abaixo ou escreva sua duvida.';}
 if(chatForm&&chatInput&&messages){chatForm.addEventListener('submit',e=>{e.preventDefault();const text=chatInput.value.trim();if(!text)return;addBubble(text,'user');chatInput.value='';setTimeout(()=>addBubble(answer(text)),250);});document.querySelectorAll('[data-chat]').forEach(b=>b.addEventListener('click',()=>{const text=b.dataset.chat;addBubble(text,'user');setTimeout(()=>addBubble(answer(text)),250);}));}
 const priceChecks=document.querySelectorAll('[data-service-check]');
 function updateTotal(){let total=0;priceChecks.forEach(c=>{if(c.checked)total+=Number(c.dataset.price||0)});const out=document.querySelector('[data-estimated-total]');if(out)out.textContent=total.toLocaleString('pt-BR',{style:'currency',currency:'BRL'});}
 priceChecks.forEach(c=>c.addEventListener('change',updateTotal));updateTotal();
});
