## Login
- Tela bem simples, centrada, com campos de login e senha.
- Pretendo implementar login social também, mas envolve o backend também.

## Dashboard
Os cards estão nessa ordem, mas o médico deve poder modificar a ordem deixando prontuários na primeira posição. Isso fará com que a primeira tela que seja aberta seja a de prontuários. Caso a aba Fotos Gerais esteja em primeiro, então é ela quem abre primeiro ao realizar o login.

## Fotos Gerais
Tabela central com fotos/dados resumidos. 
Essa tela representa a aba Fotos Gerais, em que haverão fotos de todos os pacientes do médico que fez login. 
No canto direito da área central, temos uma listagem de todas as tags presentes nas fotos, em que o médico pode buscar e selecionar. A medida que ele o faz, as fotos vão sendo filtradas de acordo.

## Agenda	
grade semanal por dias da semana;	
Modo de exibição do calendário, como semanal, mensal, anual;
Bloco de agendamento para inserir horário/nome do paciente;
Uma miniatura de calendário mensal para navegação entre meses/anos.
Quando tiver agendamento, ao clicar no nome do paciente, deve abrir o prontuário dele.

## Prontuário
O prontuário é o núcleo clínico.
Quando o médico clica na aba de prontuário, uma barra de busca aparece. Nessa barra de busca, o médico pode filtrar pelo nome do paciente.
Depois que o médico lista os pacientes com aquele nome, ou busca vazia, a lista vem ordenada e ele pode clicar em qualquer paciente da lista.
Agora no detalhe do paciente (subaba de prontuário), o médico tem acesso aos campos abaixo.
Na lateral esquerda lista seções como:
-	dados do paciente
-	evoluções 
  - Símbolo de + 
    - Comportamento: Abre um campo para o médico incluir uma nova anamnese 
  - Datas 
    - Comportamento: Na mesma tela de adicionar uma anamnese, a medida que vou clicando nas datas, um resumo da Anamnese dessa data é incluído no carrosel de anamneses para o médico conseguir comparar. 
  - documentos
    - Nessa tela teremos templates de solicitações de documentos como:
        - Receituário
        - Atestado
        - Documentos
        - Encaminhamentos
        - Obs: Cliente solicita uma integração com o Memed para geração do receituário
        - Opção de imprimir o documento
- linha do tempo
  - Nessa tela teremos um resumo em formato de linha do tempo dos procedimentos realizdos no paciente.
  - Nela, o médico pode adicionar manualmente um procedimento
  - Cada procedimento na linha do tempo deve conter:
    - Nome do procedimento
      - Data
      - Marcação
        - Na marcação teremos duas opções:
          - Foto do paciente com as marcações
          - Imagem padrão em desenho para o médico realizar as marcações manualmente.
- Registros Fotográficos 
  - Temos duas sessões nessa parte:
    - Fotos:
      - Ao adicionar uma foto, o médico pode atrelar tags a foto.
      - Essas tags permitem que ao visitar a página novamente, ele possa clicar em cada uma e ir filtrando a medida que faz. 
        - Na listagem das imagens, o médico pode clicar nas tags listadas logo acima do grid de imagens.
        - Quando um médico clica em uma imagem, essa imagem é adicionada ao carrossel de imagem logo abaixo do grid de imagens listadas.
    - Mapeamento:
      - Ainda está sendo definido

